import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pm/screens/Resources.dart';

class addResources extends StatefulWidget {
  const addResources({super.key});

  @override
  State<addResources> createState() => _addResourcesState();
}

class _addResourcesState extends State<addResources> {
  final _nameController = TextEditingController();
  final _maxController = TextEditingController();
  final _rateController = TextEditingController();
  final _costController = TextEditingController();
  final _materialController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isButtonEnabled = false;
  String _resourceType = 'Work'; // Default to 'Work'

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_updateButtonState);
    _maxController.addListener(_updateButtonState);
    _rateController.addListener(_updateButtonState);
    _costController.addListener(_updateButtonState);
    _materialController.addListener(_updateButtonState);
  }

  void _updateButtonState() {
    // Initialize to true, assuming all necessary conditions will be checked
    bool enableButton = _nameController.text.isNotEmpty;

    // Check additional conditions based on the type
    switch (_resourceType) {
      case 'Work':
        enableButton &=
            _maxController.text.isNotEmpty && _rateController.text.isNotEmpty;
        break;
      case 'Cost':
        enableButton &= _costController.text.isNotEmpty;
        break;
      case 'Material':
        enableButton &= _materialController.text.isNotEmpty &&
            _rateController.text.isNotEmpty;
        break;
    }

    if (_isButtonEnabled != enableButton) {
      setState(() {
        _isButtonEnabled = enableButton;
      });
    }
  }

  @override
  void dispose() {
    _nameController.removeListener(_updateButtonState);
    _maxController.removeListener(_updateButtonState);
    _rateController.removeListener(_updateButtonState);
    _costController.removeListener(_updateButtonState);
    _materialController.removeListener(_updateButtonState);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Resources"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Resource Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.business_center),
                  filled: true,
                  fillColor: Color.fromARGB(255, 255, 255, 255),
                ),
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: _resourceType,
                decoration: const InputDecoration(
                  labelText: 'Type',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                  filled: true,
                  fillColor: Color.fromARGB(255, 255, 255, 255),
                ),
                items: <String>['Work', 'Cost', 'Material'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _resourceType = newValue!;
                    _updateButtonState(); // Update button state based on new type
                  });
                },
              ),
              const SizedBox(height: 15),
              if (_resourceType == 'Work')
                TextFormField(
                  controller: _maxController,
                  decoration: const InputDecoration(
                    labelText: 'Max (No. of Resource)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.group),
                    filled: true,
                    fillColor: Color.fromARGB(255, 255, 255, 255),
                  ),
                  keyboardType: TextInputType.number,
                ),
              const SizedBox(height: 7),
              if (_resourceType == 'Work')
                TextFormField(
                  controller: _rateController,
                  decoration: const InputDecoration(
                    labelText: 'St.Rate (\$/hr)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.monetization_on),
                    filled: true,
                    fillColor: Color.fromARGB(255, 255, 255, 255),
                  ),
                  keyboardType: TextInputType.number,
                ),
              if (_resourceType == 'Cost')
                TextFormField(
                  controller: _costController,
                  decoration: const InputDecoration(
                    labelText: 'Cost',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.attach_money),
                    filled: true,
                    fillColor: Color.fromARGB(255, 255, 255, 255),
                  ),
                  keyboardType: TextInputType.number,
                ),
              const SizedBox(height: 7),
              if (_resourceType == 'Material')
                TextFormField(
                  controller: _materialController,
                  decoration: const InputDecoration(
                    labelText: 'Material',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.layers),
                    filled: true,
                    fillColor: Color.fromARGB(255, 255, 255, 255),
                  ),
                ),
              const SizedBox(height: 7),
              if (_resourceType == 'Material')
                TextFormField(
                  controller: _rateController,
                  decoration: const InputDecoration(
                    labelText: 'St.Rate (\$)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.monetization_on),
                    filled: true,
                    fillColor: Color.fromARGB(255, 255, 255, 255),
                  ),
                  keyboardType: TextInputType.number,
                ),
              const SizedBox(height: 20),
              Center(
                child: Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          _isButtonEnabled ? Colors.green : Colors.grey,
                      padding:
                          EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                    ),
                    onPressed: _isButtonEnabled ? _addResource : null,
                    child: const Text(
                      'Add Resource',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addResource() async {
    if (_formKey.currentState!.validate()) {
      DocumentReference counterRef = FirebaseFirestore.instance
          .collection('counters')
          .doc('resourceIdCounter');

      FirebaseFirestore.instance.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(counterRef);

        if (!snapshot.exists) {
          throw Exception("Counter document does not exist!");
        }

        Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
        int currentId = data['currentId'] as int;
        int newResourceId = currentId + 1;

        Map<String, dynamic> resourceData = {
          'id': newResourceId,
          'resourceName': _nameController.text,
          'type': _resourceType,
        };

        if (_resourceType == 'Work') {
          resourceData.addAll({
            'Max': int.tryParse(_maxController.text) ?? 0,
            'St.rate': double.tryParse(_rateController.text) ?? 0.0,
          });
        } else if (_resourceType == 'Cost') {
          resourceData['Cost'] = double.tryParse(_costController.text) ?? 0.0;
        } else if (_resourceType == 'Material') {
          resourceData.addAll({
            'material': _materialController.text,
            'St.rate': double.tryParse(_rateController.text) ?? 0.0,
          });
        }

        // This line updates your Firestore database
        DocumentReference newResourceRef = FirebaseFirestore.instance
            .collection('resources')
            .doc(newResourceId.toString());
        transaction.set(newResourceRef, resourceData);
        transaction.update(counterRef, {'currentId': newResourceId});

        // Since the transaction is async, return the new ID to be captured outside
        return newResourceId; // This ensures `newResourceId` is passed along with the transaction's result
      }).then((newResourceId) {
        // Capture the returned newResourceId here from the transaction
        print("Resource added successfully with ID: $newResourceId");
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Resource added successfully')));
        Navigator.push(context,
            MaterialPageRoute(builder: (context) => const allResources()));
      }).catchError((error) {
        print("Failed to add resource: $error");
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to add resource: $error')));
      });
    }
  }
}
