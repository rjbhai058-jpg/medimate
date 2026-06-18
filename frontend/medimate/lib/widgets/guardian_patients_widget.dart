import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../screens/guardian_qr_scanner_page.dart';
import '../widgets/add_patient_options_sheet.dart';

class GuardianPatientsWidget extends StatefulWidget {
  final String guardianId;

  final String? selectedPatientId;

  final Function(Map<String, dynamic> patient)? onPatientSelected;

  const GuardianPatientsWidget({
    super.key,
    required this.guardianId,
    this.selectedPatientId,
    this.onPatientSelected,
  });

  @override
  State<GuardianPatientsWidget> createState() => _GuardianPatientsWidgetState();
}

class _GuardianPatientsWidgetState extends State<GuardianPatientsWidget> {
  List patients = [];

  static const String baseUrl = "http://10.0.2.2:5000";

  @override
  void initState() {
    super.initState();
    loadPatients();
  }

  Future<void> loadPatients() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/users/guardian/${widget.guardianId}/patients"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;

        setState(() {
          patients = data;
        });

        if (data.isNotEmpty &&
            widget.selectedPatientId == null &&
            widget.onPatientSelected != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.onPatientSelected!(data.first);
          });
        }
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> addPatient(String patientId) async {
    try {
      await http.post(
        Uri.parse("$baseUrl/users/guardian/add-patient"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "guardianId": widget.guardianId,
          "patientId": patientId,
        }),
      );

      await loadPatients();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  void showManualIdDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Patient"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Enter Patient ID"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),

          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) {
                return;
              }

              Navigator.pop(context);

              await addPatient(controller.text.trim());
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  void showAddPatientMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => AddPatientOptionsSheet(
        onScanQr: () {
          Navigator.pop(context);

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GuardianQrScannerPage(
                onScanned: (patientId) async {
                  await addPatient(patientId);
                },
              ),
            ),
          );
        },

        onManualEntry: () {
          Navigator.pop(context);
          showManualIdDialog();
        },
      ),
    );
  }

  Widget patientBubble(Map<String, dynamic> patient) {
    final firstName = patient["firstName"] ?? "";

    final lastName = patient["lastName"] ?? "";

    final initials =
        "${firstName.isNotEmpty ? firstName[0] : ""}"
                "${lastName.isNotEmpty ? lastName[0] : ""}"
            .toUpperCase();

    final isSelected = widget.selectedPatientId == patient["_id"];

    return GestureDetector(
      onTap: () {
        widget.onPatientSelected?.call(patient);
      },

      child: Padding(
        padding: const EdgeInsets.only(right: 16),

        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(3),

              decoration: BoxDecoration(
                shape: BoxShape.circle,

                border: isSelected
                    ? Border.all(color: Colors.black, width: 2)
                    : null,
              ),

              child: CircleAvatar(
                radius: 28,

                backgroundColor: const Color(0xffE7F8F2),

                child: Text(
                  initials,

                  style: const TextStyle(
                    fontWeight: FontWeight.bold,

                    color: Color(0xff2F9D7E),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 6),

            SizedBox(
              width: 60,

              child: Text(
                firstName,

                maxLines: 1,

                overflow: TextOverflow.ellipsis,

                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget addButton() {
    return GestureDetector(
      onTap: showAddPatientMenu,

      child: Column(
        children: [
          CircleAvatar(
            radius: 28,

            backgroundColor: Colors.grey.shade200,

            child: const Icon(Icons.add, color: Colors.black54),
          ),

          const SizedBox(height: 6),

          const Text("Add", style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 95,

      child: ListView(
        scrollDirection: Axis.horizontal,

        children: [
          ...patients.map((patient) => patientBubble(patient)),

          addButton(),
        ],
      ),
    );
  }
}
