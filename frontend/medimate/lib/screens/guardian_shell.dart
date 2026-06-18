import 'package:flutter/material.dart';

import 'guardian_home_page.dart';
import 'guardian_select_patient_page.dart';
import './remove_patient_page.dart';
import 'guardian_profile.dart';

class GuardianShell extends StatefulWidget {
  final Map<String, dynamic> user;

  const GuardianShell({super.key, required this.user});

  @override
  State<GuardianShell> createState() => _GuardianShellState();
}

class _GuardianShellState extends State<GuardianShell> {
  int currentIndex = 0;

  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();

    pages = [
      GuardianHomePage(user: widget.user),

      GuardianSelectPatientPage(guardianId: widget.user["_id"]),
      RemovePatientPage(guardianId: widget.user["_id"]),

      GuardianProfilePage(user: widget.user),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],

      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,

        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: "Home",
          ),

          NavigationDestination(
            icon: Icon(Icons.medication_outlined),
            selectedIcon: Icon(Icons.medication),
            label: "Medication",
          ),

          NavigationDestination(
            icon: Icon(Icons.person_remove_outlined),
            selectedIcon: Icon(Icons.person_remove),
            label: "Remove",
          ),

          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
