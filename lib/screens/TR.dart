import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

class TaskAndResources extends StatefulWidget {
  const TaskAndResources({super.key});

  @override
  State<TaskAndResources> createState() => _TaskAndResourcesState();
}

class _TaskAndResourcesState extends State<TaskAndResources> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tasks and Resources"),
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
                  return Center(
                    child: Lottie.asset('assets/animations/loading.json',
                        height: 100, width: 100),
                  );
                }
                if (!taskSnapshot.hasData || taskSnapshot.data!.docs.isEmpty) {
                  return Center(child: const Text('No tasks available'));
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
                              } else if (snapshot.hasData &&
                                  snapshot.data!.exists) {
                                Map<String, dynamic> data = snapshot.data!
                                    .data() as Map<String, dynamic>;
                                List<dynamic> resourceNames =
                                    data['resource IDs'] ?? [];
                                if (resourceNames.isEmpty) {
                                  print(
                                      "Resource IDs is empty for task: ${task['id']}");
                                } else {
                                  print(
                                      "Resource IDs for task ${task['id']}: $resourceNames");
                                }
                                return Text(resourceNames.join(", "));
                              } else {
                                print(
                                    "No assignment data found for task: ${task['id']}");
                                return const Text(' ');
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
