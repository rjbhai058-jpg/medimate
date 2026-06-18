import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RemovePatientPage extends StatefulWidget {
  final String guardianId;

  const RemovePatientPage({super.key, required this.guardianId});

  @override
  State<RemovePatientPage> createState() => _RemovePatientPageState();
}

class _RemovePatientPageState extends State<RemovePatientPage> {
  Future<void> cancelRemoval(String patientId) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/users/guardian/cancel-removal"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "guardianId": widget.guardianId,
          "patientId": patientId,
        }),
      );

      if (response.statusCode == 200) {
        await loadPatients();

        if (!mounted) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Patient restored")));
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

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

  Future<void> removePatient(String patientId) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/users/guardian/remove-patient"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "guardianId": widget.guardianId,
          "patientId": patientId,
        }),
      );

      if (response.statusCode == 200) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Patient scheduled for removal in 3 days"),
          ),
        );

        await loadPatients();
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> showDeleteDialog(Map patient) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        surfaceTintColor: Colors.transparent,

        title: const Text(
          "Remove Patient",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),

        content: Text(
          "Are you sure you want to remove ${patient["firstName"]} ${patient["lastName"]}?\n\nThe patient will remain linked for 3 days and then be removed automatically.",
          style: const TextStyle(color: Colors.white),
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel", style: TextStyle(color: Colors.white)),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Remove"),
          ),
        ],
      ),
    );

    if (result == true) {
      await removePatient(patient["_id"]);
    }
  }

  Widget patientCard(Map patient) {
    final bool scheduled = patient["scheduledForRemoval"] == true;
    return InkWell(
      borderRadius: BorderRadius.circular(18),

      onTap: () {
        showDeleteDialog(patient);
      },

      child: Container(
        margin: const EdgeInsets.only(bottom: 14),

        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: scheduled ? const Color(0xFFFFF8E8) : Colors.white,

          borderRadius: BorderRadius.circular(18),

          border: Border.all(color: Colors.grey.shade200),
        ),

        child: Row(
          children: [
            CircleAvatar(
              radius: 26,

              backgroundColor: scheduled
                  ? const Color(0xFFFFE0B2)
                  : const Color(0xffFDEAEA),

              child: Text(
                "${patient["firstName"][0]}${patient["lastName"][0]}"
                    .toUpperCase(),

                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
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
                    patient["patientInfo"]?["conditions"]?.isNotEmpty == true
                        ? patient["patientInfo"]["conditions"].join(", ")
                        : "No Conditions",

                    style: const TextStyle(color: Colors.grey),
                  ),
                  if (scheduled)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        "Removal scheduled (3 day grace period)",
                        style: TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            scheduled
                ? IconButton(
                    onPressed: () async {
                      await cancelRemoval(patient["_id"]);
                    },
                    icon: const Icon(
                      Icons.person_add_alt_1,
                      color: Colors.orange,
                    ),
                  )
                : const Icon(Icons.delete_outline, color: Colors.red),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF6F7FB),

      appBar: AppBar(title: const Text("Remove Patient")),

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
