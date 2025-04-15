// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:pm/model/task.dart';

// void addTaskToFirestore(Task task) {
//   FirebaseFirestore.instance
//       .collection('tasks')
//       .doc(task.id.toString())
//       .set(task.toJson())
//       .then((value) => print("Task Added"))
//       .catchError((error) => print("Failed to add task: $error"));
// }

// void getTasksFromFirestore() {
//   FirebaseFirestore.instance.collection('tasks').get().then((querySnapshot) {
//     for (var doc in querySnapshot.docs) {
//       // Optionally convert each doc to Task object if needed
//       Task task = Task(
//         doc.data()['id'],
//         doc.data()['name'],
//         doc.data()['duration'],
//         (doc.data()['startDate'] as Timestamp).toDate(),
//         (doc.data()['endDate'] as Timestamp).toDate(),
//       );
//       print(task); // Or handle the task object as required
//     }
//   });
// }
