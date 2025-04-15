import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:pm/screens/Cost.dart';
import 'package:pm/screens/Home.dart';
import 'package:pm/screens/Resources.dart';
import 'package:pm/screens/TR.dart';
import 'package:pm/screens/Tasks.dart';
import 'package:pm/screens/TotalCost.dart';
import 'package:pm/widgets/my_list_title.dart';

class drawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Color.fromARGB(255, 10, 62, 105),
      child:
          Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Column(
          children: [
            //header photo
            DrawerHeader(
                child: Center(
              child: Lottie.asset('assets/animations/Animation.json',
                  height: 250, width: 250),
            )),

            // home list title
            MyListTitle(
              icon: Icons.home,
              text: 'H O M E',
              onTap: () {
                Navigator.push(
                    context, MaterialPageRoute(builder: (context) => Home()));
              },
            ),

            // profile
            MyListTitle(
              icon: Icons.task,
              text: 'T A S K S ',
              onTap: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (context) => const allTasks()));
              },
            ),
            MyListTitle(
              icon: Icons.extension,
              text: 'R E S O U R S E',
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const allResources()));
              },
            ),
            MyListTitle(
              icon: Icons.assignment_ind,
              text: 'T A S K & R E S O U R S E',
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const TaskAndResources()));
              },
            ),
            MyListTitle(
              icon: Icons.monetization_on_rounded,
              text: 'C O S T',
              onTap: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (context) => const cost()));
              },
            ),
            MyListTitle(
              icon: Icons.insert_chart_rounded,
              text: 'P R O J E C T C O S T',
              onTap: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (context) => const TotalCost()));
              },
            ),
          ],
        ),

        // Logout
        const Padding(
            padding: EdgeInsets.only(bottom: 30),
            child: Text(
              "Done By KSU student",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ))
      ]),
    );
  }
}
