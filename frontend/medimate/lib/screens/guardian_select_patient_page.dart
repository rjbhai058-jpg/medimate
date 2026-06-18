import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../patient_pages/add_medication_page.dart';

class GuardianSelectPatientPage extends StatefulWidget {
  final String guardianId;

  const GuardianSelectPatientPage({super.key, required this.guardianId});

  @override
  State<GuardianSelectPatientPage> createState() =>
      _GuardianSelectPatientPageState();
}

class _GuardianSelectPatientPageState extends State<GuardianSelectPatientPage> {
  List patients = [];

  bool loading = true;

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
        setState(() {
          patients = jsonDecode(response.body);
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        loading = false;
      });
    }
  }

  Widget patientCard(Map patient) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),

      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddMedicationPage(patientId: patient["_id"]),
          ),
        );
      },

      child: Container(
        margin: const EdgeInsets.only(bottom: 14),

        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(18),

          border: Border.all(color: Colors.grey.shade200),
        ),

        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: const Color(0xffE7F8F2),

              child: Text(
                "${patient["firstName"][0]}${patient["lastName"][0]}"
                    .toUpperCase(),

                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xff2F9D7E),
                ),
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    "${patient["firstName"]} ${patient["lastName"]}",

                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    patient["patientInfo"]?["conditions"]?.isNotEmpty
                        ? patient["patientInfo"]["conditions"].join(", ")
                        : "No Conditions",

                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),

            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF6F7FB),

      appBar: AppBar(title: const Text("Select Patient")),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(20),

              itemCount: patients.length,

              itemBuilder: (_, index) => patientCard(patients[index]),
            ),
    );
  }
}
