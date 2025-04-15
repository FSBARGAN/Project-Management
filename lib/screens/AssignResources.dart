import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:pm/screens/TR.dart';

class assignResources extends StatefulWidget {
  const assignResources({super.key});

  @override
  State<assignResources> createState() => _assignResourcesState();
}

class _assignResourcesState extends State<assignResources> {
  List<Map<String, dynamic>> tasks = [];
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  Map<String, List<String>> selectedResources = {};

  @override
  void initState() {
    super.initState();
    fetchTasks();
  }

  void fetchTasks() async {
    _db.collection('tasks').orderBy('id').get().then((snapshot) {
      final List<Map<String, dynamic>> fetchedTasks = [];
      for (var doc in snapshot.docs) {
        Map<String, dynamic> task = doc.data();
        task['id'] = task['id'] ?? doc.id;
        fetchedTasks.add(task);
      }
      setState(() {
        tasks = fetchedTasks;
      });
    }).catchError((error) {
      print("Error fetching tasks: $error");
    });
  }

  void showResourceSelectionDialog(String taskId) async {
    try {
      // Fetch all resources to show in the dialog
      var resourcesSnapshot = await _db.collection('resources').get();
      var resources = resourcesSnapshot.docs
          .map((doc) => doc.data()['resourceName'].toString())
          .toList();

      // Get the previously selected resources for this task
      final List<String> previouslySelectedResources =
          selectedResources[taskId] ?? [];

      // Fetch the resources already assigned to this task
      final assignedResourcesSnapshot =
          await _db.collection('assignment').doc(taskId).get();
      final List<String> assignedResources = List<String>.from(
          assignedResourcesSnapshot.data()?['resource IDs'] ?? []);

      // Initialize the selection state locally
      final Map<String, bool> resourceSelections = {};
      for (var resource in resources) {
        // Check if the resource is already assigned to this task
        bool isAssigned = assignedResources.contains(resource);
        resourceSelections[resource] =
            isAssigned || previouslySelectedResources.contains(resource);
      }

      // Show the selection dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return StatefulBuilder(
            builder: (BuildContext context, StateSetter setDialogState) {
              return AlertDialog(
                title: Text('Select Resources'),
                content: SingleChildScrollView(
                  child: ListBody(
                    children: resources.map((resource) {
                      return CheckboxListTile(
                        title: Text(resource),
                        value: resourceSelections[resource] ?? false,
                        onChanged: (bool? newValue) {
                          setDialogState(() {
                            resourceSelections[resource] = newValue ?? false;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                actions: [
                  TextButton(
                    child: Text('Cancel'),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                  TextButton(
                    child: Text('Assign'),
                    onPressed: () {
                      List<String> selectedResources = resourceSelections
                          .entries
                          .where((entry) => entry.value)
                          .map((entry) => entry.key)
                          .toList();

                      // Determine resources to add (newly selected resources)
                      List<String> resourcesToAdd = selectedResources
                          .where((resource) =>
                              !assignedResources.contains(resource))
                          .toList();

                      // Determine resources to remove (resources that were unselected)
                      List<String> resourcesToRemove = assignedResources
                          .where((resource) =>
                              !selectedResources.contains(resource))
                          .toList();

                      // Update assigned resources
                      updateAssignedResources(
                          taskId, resourcesToAdd, resourcesToRemove);
                      this.selectedResources[taskId] = selectedResources;
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              );
            },
          );
        },
      );
    } catch (error) {
      print("Error showing resource selection dialog: $error");
    }
  }

  void updateAssignedResources(String taskId, List<String> selectedResourceIds,
      List<String> removedResourceIds) {
    try {
      // Prepare data for Firestore
      Map<String, dynamic> data = {
        'task ID': taskId,
      };

      // If there are resources to add, include them in the data
      if (selectedResourceIds.isNotEmpty) {
        data['resource IDs'] = FieldValue.arrayUnion(selectedResourceIds);
      }

      // If there are resources to remove, include them in the data
      if (removedResourceIds.isNotEmpty) {
        data['resource IDs'] = FieldValue.arrayRemove(removedResourceIds);
      }

      // Update the document with the new resource IDs
      _db
          .collection('assignment')
          .doc(taskId)
          .set(data, SetOptions(merge: true))
          .then((_) {
        print('Assignment successfully updated.');
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Resources successfully assigned to task.')));
        Navigator.push(context,
            MaterialPageRoute(builder: (context) => const TaskAndResources()));
      }).catchError((error) {
        print('Error updating assignment: $error');
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to assign resources.')));
      });
    } catch (error) {
      print("Error updating assigned resources: $error");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Assign Resources"),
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
            DataColumn(
                label: Text('Assign Resources',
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
                DataCell(Text(task['id'].toString())),
                DataCell(Text(task['name'] ?? 'No Name Provided')),
                DataCell(Text('${task['duration']} days')),
                DataCell(Text(DateFormat('dd/MM/yyyy')
                    .format(task['startDate'].toDate()))),
                DataCell(Text(
                    DateFormat('dd/MM/yyyy').format(task['endDate'].toDate()))),
                DataCell(IconButton(
                  icon: Icon(Icons.assignment),
                  onPressed: () =>
                      showResourceSelectionDialog(task['id'].toString()),
                )),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
