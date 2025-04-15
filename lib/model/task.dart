import 'package:cloud_firestore/cloud_firestore.dart';

class Task {
  final int id;
  final String name;
  final int duration;
  final DateTime startDate;
  final DateTime endDate;

  Task(this.id, this.name, this.duration, this.startDate, this.endDate);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'duration': duration,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
    };
  }
}
