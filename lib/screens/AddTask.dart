import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:pm/screens/Home.dart';
import 'package:pm/screens/Tasks.dart';

class addTask extends StatefulWidget {
  const addTask({super.key});

  @override
  State<addTask> createState() => _addTaskState();
}

class _addTaskState extends State<addTask> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _nameController = TextEditingController();
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();
  int _duration = 0;
  bool _isButtonEnabled = false;

  @override
  void initState() {
    super.initState();
    fetchCurrentTaskId();
    _nameController.addListener(_updateButtonState);
  }

  void fetchCurrentTaskId() {
    FirebaseFirestore.instance
        .collection('counters')
        .doc('tasksIdCounter')
        .get()
        .then((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        Map<String, dynamic> data = snapshot.data()
            as Map<String, dynamic>; // Ensure data is cast correctly
        if (data.containsKey('ID')) {
          int currentId = data['ID'];
          int newTaskId = currentId + 1; // Prepare the next ID
          _idController.text =
              newTaskId.toString(); // Set the next ID in the UI
        } else {
          print("Counter document is missing the 'ID' field");
        }
      } else {
        print("Counter document does not exist");
      }
    }).catchError((error) {
      print("Error fetching task ID: $error");
    });
  }

  void _updateButtonState() {
    bool fieldsFilled =
        _idController.text.isNotEmpty && _nameController.text.isNotEmpty;

    setState(() {
      _isButtonEnabled =
          fieldsFilled; // Button enabled based only on text fields
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _updateDuration() {
    setState(() {
      _duration = _endDate.difference(_startDate).inDays + 1;
    });
  }

  void _addTask() {
    if (_formKey.currentState!.validate()) {
      final int id =
          int.parse(_idController.text); // Use the ID from the controller
      final String name = _nameController.text;

      // Add the task
      FirebaseFirestore.instance.collection('tasks').doc(id.toString()).set({
        'id': id,
        'name': name,
        'duration': _duration,
        'startDate': Timestamp.fromDate(_startDate),
        'endDate': Timestamp.fromDate(_endDate),
      }).then((_) {
        // Task added successfully, now increment the counter
        FirebaseFirestore.instance
            .collection('counters')
            .doc('tasksIdCounter')
            .update({
          'ID':
              id // Update the counter to the current ID since the task addition is confirmed
        }).then((_) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Task Added Successfully")));
          Navigator.push(context,
              MaterialPageRoute(builder: (context) => const allTasks()));
        }).catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Failed to update task counter: $error")));
        });
      }).catchError((error) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to add task: $error")));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Task"),
        centerTitle: true,
        leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (context) => Home()))),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              buildTextField(_idController, 'Task ID', Icons.confirmation_num,
                  readOnly: true), // Set readOnly to true
              buildTextField(_nameController, 'Task Name', Icons.text_fields),
              buildDateTile('Start Date', _startDate, true),
              buildDateTile('End Date', _endDate, false),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text("Duration: $_duration days",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _isButtonEnabled ? Colors.green : Colors.grey,
                  padding: EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                ),
                onPressed: _isButtonEnabled ? _addTask : null,
                child: const Text('Add Task',
                    style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTextField(
      TextEditingController controller, String label, IconData icon,
      {bool readOnly = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        readOnly:
            readOnly, // Make the field read-only based on the passed parameter
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
          prefixIcon: Icon(icon),
          fillColor: readOnly
              ? Colors.grey[200]
              : Colors.white, // Change color if read-only
          filled: true,
        ),
        keyboardType:
            label == 'Task ID' ? TextInputType.number : TextInputType.text,
      ),
    );
  }

  Widget buildDateTile(String label, DateTime date, bool isStartDate) {
    return ListTile(
      title: Text("$label: ${DateFormat('dd/MM/yyyy').format(date)}"),
      trailing: Icon(Icons.calendar_today, color: Colors.deepPurple),
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null && picked != date) {
          setState(() {
            if (isStartDate) {
              _startDate = picked;
              _endDate = _endDate.isBefore(_startDate) ? _startDate : _endDate;
            } else {
              _endDate = picked;
            }
            _updateDuration();
          });
        }
      },
    );
  }
}
