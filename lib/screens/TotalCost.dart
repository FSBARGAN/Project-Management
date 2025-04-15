import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

class TotalCost extends StatefulWidget {
  const TotalCost({Key? key}) : super(key: key);

  @override
  State<TotalCost> createState() => _TotalCostState();
}

class _TotalCostState extends State<TotalCost> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  double totalProjectCost = 0.0;
  List<Map<String, dynamic>> tasksData = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      QuerySnapshot assignmentSnapshot =
          await _db.collection('assignment').get();
      List<String> taskIds =
          assignmentSnapshot.docs.map((doc) => doc.id).toList();

      if (taskIds.isNotEmpty) {
        QuerySnapshot tasksSnapshot = await _db
            .collection('tasks')
            .where(FieldPath.documentId, whereIn: taskIds)
            .get();

        List<Map<String, dynamic>> loadedTasksData = [];

        for (var taskDoc in tasksSnapshot.docs) {
          var taskData = taskDoc.data() as Map<String, dynamic>;
          taskData['id'] = taskDoc.id;
          double taskCost = await calculateTaskCost(taskDoc.id);
          taskData['taskCost'] = taskCost; // Store task cost

          // Fetch and store resource IDs safely
          DocumentSnapshot assignmentDoc =
              await _db.collection('assignment').doc(taskDoc.id).get();
          var assignmentData = assignmentDoc.data()
              as Map<String, dynamic>?; // Cast safely to Map
          taskData['resource IDs'] = List<String>.from(
              assignmentData?['resource IDs'] as List<dynamic>? ?? []);

          loadedTasksData.add(taskData);
        }

        double projectCost = loadedTasksData.fold(
            0.0, (sum, task) => sum + (task['taskCost'] ?? 0.0));

        setState(() {
          tasksData = loadedTasksData;
          totalProjectCost = projectCost;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching data: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<double> calculateTaskCost(String taskId) async {
    double taskCost = 0.0;
    try {
      var assignmentDoc = await _db.collection('assignment').doc(taskId).get();
      if (!assignmentDoc.exists) {
        print("Assignment document for Task ID $taskId does not exist");
        return 0.0;
      }
      var taskDoc = await _db.collection('tasks').doc(taskId).get();
      var duration = (taskDoc.data()?['duration'] as num? ?? 1).toDouble();

      // Assuming the field name is corrected and confirmed
      var resourceNames = List<String>.from(
          assignmentDoc.data()?['resource IDs'] as List<dynamic>? ?? []);
      print(
          "Task ID $taskId, Resource Names: $resourceNames"); // Log resource names for debugging

      if (resourceNames.isEmpty) {
        print(
            "No resources listed for Task ID $taskId"); // Log if no resources are found
        return 0.0;
      }

      for (String resourceName in resourceNames) {
        var resourceQuery = await _db
            .collection('resources')
            .where('resourceName', isEqualTo: resourceName)
            .get();

        for (var doc in resourceQuery.docs) {
          var data = doc.data();
          var type = data['type'] as String;
          switch (type) {
            case 'Cost':
              taskCost += (data['Cost'] as num? ?? 0.0).toDouble();
              break;
            case 'Material':
              var material = data['material'] as String;
              var baseCost = (data['St.rate'] as num? ?? 0.0).toDouble();
              taskCost += material == '0'
                  ? baseCost * 10
                  : material == '00'
                      ? baseCost * 100
                      : baseCost;
              break;
            case 'Work':
              var standardRate = (data['St.rate'] as num? ?? 0.0).toDouble();
              taskCost += standardRate * 8 * duration;
              break;
          }
        }
      }
    } catch (e) {
      print('Error calculating task cost for Task ID $taskId: $e');
    }

    print("Calculated Task Cost for Task ID $taskId: $taskCost");
    return taskCost;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Cost'),
        centerTitle: true,
      ),
      body: isLoading
          ? Center(
              child: Lottie.asset('assets/animations/loading.json',
                  height: 100, width: 100),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: MaterialStateProperty.all(
                    const Color.fromARGB(255, 10, 74, 105)),
                columns: const [
                  DataColumn(
                      label: Text('Task ID',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white))),
                  DataColumn(
                      label: Text('Task Name',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white))),
                  DataColumn(
                      label: Text('Duration',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white))),
                  DataColumn(
                      label: Text('Start Date',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white))),
                  DataColumn(
                      label: Text('Finish Date',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white))),
                  DataColumn(
                      label: Text('Assigned Resources',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white))),
                  DataColumn(
                      label: Text('Total Cost',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white))),
                ],
                rows: tasksData.map<DataRow>((task) {
                  return DataRow(
                    cells: [
                      DataCell(Text(task['id'].toString())),
                      DataCell(Text(task['name'] ?? 'No Name Provided')),
                      DataCell(Text('${task['duration']} days')),
                      DataCell(Text(DateFormat('dd/MM/yyyy')
                          .format((task['startDate'] as Timestamp).toDate()))),
                      DataCell(Text(DateFormat('dd/MM/yyyy')
                          .format((task['endDate'] as Timestamp).toDate()))),
                      DataCell(Text(
                          (task['resource IDs'] as List<dynamic>? ?? [])
                              .join(", "))),
                      DataCell(Text(
                          '\$${(task['taskCost'] ?? 0.0).toStringAsFixed(2)}')),
                    ],
                  );
                }).toList()
                  ..add(
                    DataRow(
                      color: MaterialStateProperty.resolveWith<Color>(
                          (Set<MaterialState> states) {
                        return const Color.fromARGB(181, 158, 158, 158);
                      }),
                      cells: [
                        const DataCell(Text('Total Project Cost',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                        DataCell(Text('')),
                        DataCell(Text('')),
                        DataCell(Text('')),
                        DataCell(Text('')),
                        DataCell(Text('')),
                        DataCell(Text(
                            '\$${totalProjectCost.toStringAsFixed(2)}',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                    ),
                  ),
              ),
            ),
    );
  }
}
