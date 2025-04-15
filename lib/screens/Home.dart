import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pm/screens/AddResources.dart';
import 'package:pm/screens/AddTask.dart';
import 'package:pm/screens/AssignResources.dart';
import 'package:pm/screens/drawer.dart';

class Home extends StatefulWidget {
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Home",
            style: GoogleFonts.alexandria(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      drawer: drawer(),
      body: SingleChildScrollView(
        // Added to ensure responsiveness
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.all(24.0),
              child: Text(
                "Manage Your Business!",
                style: GoogleFonts.alexandria(
                  color: Colors.blueGrey[800],
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
            ),
            SizedBox(height: 30),
            Center(
              child: Column(
                children: [
                  _buildFeatureCard(
                      "Add Task", Icons.add_task, () => addTask()),
                  SizedBox(height: 30),
                  _buildFeatureCard(
                      "Add Resource", Icons.add_box, () => addResources()),
                  SizedBox(height: 30),
                  _buildFeatureCard("Assign Resource", Icons.assignment_ind,
                      () => assignResources()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard(String title, IconData icon, Function onTap) {
    return InkWell(
      onTap: () {
        Navigator.push(
            context, MaterialPageRoute(builder: (context) => onTap()));
      },
      child: Container(
        height: 150,
        width: 200,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 0,
              blurRadius: 10,
              offset: Offset(0, 4), // changes position of shadow
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.blueGrey[800]),
            SizedBox(height: 10),
            Text(
              title,
              style: GoogleFonts.alexandria(
                color: Colors.blueGrey[800],
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
