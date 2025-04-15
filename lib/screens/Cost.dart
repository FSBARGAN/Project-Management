import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class cost extends StatefulWidget {
  const cost({super.key});

  @override
  State<cost> createState() => _costState();
}

class _costState extends State<cost> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<double> calculateTotalCost(FirebaseFirestore db, String taskId) async {
    // First, fetch the task to retrieve its duration
    var taskDoc = await db.collection('tasks').doc(taskId).get();
    var duration = (taskDoc.data()?['duration'] as num? ?? 1)
        .toDouble(); // Default to 1 if not specified

    // Fetch the resource names assigned to this task
    var assignmentDoc = await db.collection('assignment').doc(taskId).get();
    var resourceNames =
        List<String>.from(assignmentDoc.data()?['resource IDs'] ?? []);

    double totalCost = 0.0;

    // You need to fetch resources based on their names now
    for (String resourceName in resourceNames) {
      var resourceQuery = await db
          .collection('resources')
          .where('resourceName', isEqualTo: resourceName)
          .get();

      for (var doc in resourceQuery.docs) {
        var data = doc.data();
        var type = data['type'] as String;

        switch (type) {
          case 'Cost':
            totalCost += (data['Cost'] as num? ?? 0.0).toDouble();
            break;
          case 'Material':
            var material = data['material'] as String;
            var baseCost = (data['St.rate'] as num? ?? 0.0).toDouble();
            if (material == '0') {
              totalCost += baseCost * 10;
            } else if (material == '00') {
              totalCost += baseCost * 100;
            }
            break;
          case 'Work':
            var standardRate = (data['St.rate'] as num? ?? 0.0).toDouble();
            totalCost += standardRate * 8 * duration;
            break;
          default:
            // Handle unknown types or add additional type cases as needed
            break;
        }
      }
    }

    return totalCost;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cost"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: StreamBuilder<QuerySnapshot>(
          stream: _db.collection('assignment').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Text('No tasks with assigned resources');
            }
            // Build a list of task IDs that have resources assigned
            List<String> taskIds =
                snapshot.data!.docs.map((doc) => doc.id).toList();
            return StreamBuilder<QuerySnapshot>(
              stream: _db
                  .collection('tasks')
                  .where(FieldPath.documentId, whereIn: taskIds)
                  .snapshots(),
              builder: (context, taskSnapshot) {
                if (taskSnapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }
                if (!taskSnapshot.hasData || taskSnapshot.data!.docs.isEmpty) {
                  return const Text('No tasks available');
                }
                final List<Map<String, dynamic>> tasks =
                    taskSnapshot.data!.docs.map((doc) {
                  var data = doc.data() as Map<String, dynamic>;
                  data['id'] = doc.id;
                  return data;
                }).toList();
                return DataTable(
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
                  rows: tasks.map((task) {
                    return DataRow(
                      color: MaterialStateProperty.resolveWith<Color>(
                          (Set<MaterialState> states) {
                        return (tasks.indexOf(task) % 2 == 0)
                            ? Colors.grey[200]!
                            : Colors.white; // Alternating row colors
                      }),
                      cells: [
                        DataCell(Text(task['id'].toString())),
                        DataCell(Text(task['name'] ?? 'No Name Provided')),
                        DataCell(Text('${task['duration']} days')),
                        DataCell(Text(DateFormat('dd/MM/yyyy').format(
                            (task['startDate'] as Timestamp).toDate()))),
                        DataCell(Text(DateFormat('dd/MM/yyyy')
                            .format((task['endDate'] as Timestamp).toDate()))),
                        DataCell(
                          StreamBuilder<DocumentSnapshot>(
                            stream: _db
                                .collection('assignment')
                                .doc(task['id'])
                                .snapshots(),
                            builder: (BuildContext context,
                                AsyncSnapshot<DocumentSnapshot> snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Text("Loading...");
                              }
                              if (snapshot.hasData && snapshot.data!.exists) {
                                Map<String, dynamic> data = snapshot.data!
                                    .data() as Map<String, dynamic>;
                                List<dynamic> resourceNames =
                                    data['resource IDs'] ?? [];
                                return Text(resourceNames.join(
                                    ", ")); // Displaying resource names directly
                              } else {
                                return const Text('No resources assigned');
                              }
                            },
                          ),
                        ),
                        DataCell(
                          FutureBuilder<double>(
                            future: calculateTotalCost(_db, task['id']),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Text("Calculating Costs...");
                              }
                              if (snapshot.hasData) {
                                return Text(
                                    "\$${snapshot.data!.toStringAsFixed(2)}");
                              } else {
                                return const Text('No cost available');
                              }
                            },
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
