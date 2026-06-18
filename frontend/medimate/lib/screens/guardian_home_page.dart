import 'package:flutter/material.dart';

import '../widgets/user_header.dart';
import '../widgets/guardian_patients_widget.dart';
import '../widgets/medication_tabs_section.dart';

import '../services/medication_service.dart';
import '../../models/medication_model.dart';

class GuardianHomePage extends StatefulWidget {
  final Map<String, dynamic> user;

  const GuardianHomePage({super.key, required this.user});

  @override
  State<GuardianHomePage> createState() => _GuardianHomePageState();
}

class _GuardianHomePageState extends State<GuardianHomePage> {
  final MedicationService _medicationService = MedicationService();

  List<MedicationApiModel> medications = [];

  String? selectedPatientId;

  bool loading = false;

  Future<void> loadPatientMedications(String patientId) async {
    setState(() {
      loading = true;
      selectedPatientId = patientId;
    });

    try {
      final data = await _medicationService.getPatientMedications(patientId);

      setState(() {
        medications = data;
      });
    } catch (e) {
      debugPrint(e.toString());
    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    print("BUILDING GUARDIAN HOME");

    return Scaffold(
      backgroundColor: const Color(0xffF6F7FB),

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UserHeader(
              title: "Monitoring",
              name: "${widget.user["firstName"]} ${widget.user["lastName"]}",
            ),

            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),

              child: GuardianPatientsWidget(
                guardianId: widget.user["_id"],

                onPatientSelected: (patient) {
                  loadPatientMedications(patient["_id"]);
                },
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),

                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : selectedPatientId == null
                    ? const Center(
                        child: Text("Select a patient to view medications"),
                      )
                    : MedicationTabsWidget(
                        title: "Patient Medications",

                        medications: medications,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
