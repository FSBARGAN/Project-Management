import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // For formatting dates

class allTasks extends StatefulWidget {
  const allTasks({super.key});

  @override
  State<allTasks> createState() => _allTasksState();
}

class _allTasksState extends State<allTasks> {
  List<Map<String, dynamic>> tasks = [];

  @override
  void initState() {
    super.initState();
    fetchTasks();
  }

  void fetchTasks() async {
    FirebaseFirestore.instance
        .collection('tasks')
        .orderBy('id') // Orders the tasks by the 'id' field
        .get()
        .then((snapshot) {
      final List<Map<String, dynamic>> fetchedTasks = [];
      for (var doc in snapshot.docs) {
        Map<String, dynamic> task = doc.data();
        // Ensure to add 'id' as a separate field if it's not already included:
        task['id'] =
            task['id'] ?? doc.id; // Fallback to doc.id if 'id' is not a field
        fetchedTasks.add(task);
      }
      setState(() {
        tasks = fetchedTasks;
      });
    }).catchError((error) {
      print("Error fetching tasks: $error");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("All Tasks"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor:
              MaterialStateProperty.all(const Color.fromARGB(255, 10, 74, 105)),
          columns: const [
            DataColumn(
                label: Text('Task ID',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white))),
            DataColumn(
                label: Text('Task Name',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white))),
            DataColumn(
                label: Text('Duration',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white))),
            DataColumn(
                label: Text('Start Date',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white))),
            DataColumn(
                label: Text('Finish Date',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white))),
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
                  DataCell(Text(
                      task['id'].toString())), // Assuming 'id' is the task ID
                  DataCell(Text(task['name'] ?? 'No Name Provided')),
                  DataCell(Text('${task['duration']} days')),
                  DataCell(Text(DateFormat('dd/MM/yyyy')
                      .format(task['startDate'].toDate()))),
                  DataCell(Text(DateFormat('dd/MM/yyyy')
                      .format(task['endDate'].toDate()))),
                ]);
          }).toList(),
        ),
      ),
    );
  }
}
