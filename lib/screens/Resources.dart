import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class allResources extends StatefulWidget {
  const allResources({super.key});

  @override
  State<allResources> createState() => _allResourcesState();
}

class _allResourcesState extends State<allResources> {
  List<Map<String, dynamic>> _resources = [];

  @override
  void initState() {
    super.initState();
    fetchResources();
  }

  Future<void> fetchResources() async {
    FirebaseFirestore.instance
        .collection('resources')
        .orderBy('id') // Order the results by 'id'
        .get()
        .then((snapshot) {
      List<Map<String, dynamic>> resources = snapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();
      setState(() {
        _resources = resources;
      });
    }).catchError((error) {
      print("Error fetching resources: $error");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text("All Resources"),
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor:
              MaterialStateProperty.all(const Color.fromARGB(255, 10, 74, 105)),
          columns: const [
            // DataColumn(label: Text('ID')),
            DataColumn(
                label: Text('Resource Name',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white))),
            DataColumn(
                label: Text('Type',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white))),
            DataColumn(
                label: Text('Material',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white))),
            DataColumn(
                label: Text('Max (No. of Resource)',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white))),
            DataColumn(
                label: Text('St.Rate',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white))),
            DataColumn(
                label: Text('Cost',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white))),
          ],
          rows: _resources
              .map((resource) => DataRow(
                    color: MaterialStateProperty.resolveWith<Color>(
                        (Set<MaterialState> states) {
                      return (_resources.indexOf(resource) % 2 == 0)
                          ? Colors.grey[200]!
                          : Colors.white; // Alternating row colors
                    }),
                    cells: [
                      // DataCell(Text(resource['id'].toString())),
                      DataCell(Text(resource['resourceName'] ?? ' ')),
                      DataCell(Text(resource['type'] ?? ' ')),
                      DataCell(Text(resource['material'] ?? ' ')),
                      DataCell(Text(resource['Max'] != null
                          ? "${resource['Max'].toString()} %"
                          : ' ')),
                      DataCell(Text(
                        resource['type'] == "Material"
                            ? "${resource['St.rate'].toString()} \$"
                            : resource['type'] == "Work"
                                ? "${resource['St.rate'].toString()} \$/hr"
                                : '',
                      )),

                      DataCell(Text(resource['Cost'] != null
                          ? "${resource['Cost'].toString()}\$"
                          : ' ')),
                    ],
                  ))
              .toList(),
        ),
      ),
    );
  }
}
