import 'package:flutter/material.dart';

import 'patient_home_page.dart';
import '../patient_pages/patient_meds_page.dart';
import '../patient_pages/patient_schedule_page.dart';
import '../patient_pages/patient_profile_page.dart';
import '../patient_pages/patient_reports_page.dart';

import '../widgets/patient_bottom_navbar.dart';

class PatientShell extends StatefulWidget {
  final Map<String, dynamic> user;

  const PatientShell({super.key, required this.user});

  @override
  State<PatientShell> createState() => _PatientShellState();
}

class _PatientShellState extends State<PatientShell> {
  int currentIndex = 0;

  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();

    pages = [
      PatientHomePage(user: widget.user),
      PatientMedsPage(patientId: widget.user["_id"]),
      PatientSchedulePage(patientId: widget.user["_id"]),

      PatientReportsPage(),

      PatientProfilePage(patientId: widget.user["_id"]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final safeIndex = (currentIndex >= 0 && currentIndex < pages.length)
        ? currentIndex
        : 0;

    return Scaffold(
      body: IndexedStack(index: safeIndex, children: pages),
      bottomNavigationBar: PatientBottomNavBar(
        currentIndex: safeIndex,
        onTap: (index) {
          print("CLICKED TAB = $index");

          setState(() {
            currentIndex = (index >= 0 && index < pages.length) ? index : 0;
          });

          print("CURRENT INDEX = $currentIndex");
        },
      ),
    );
  }
}
