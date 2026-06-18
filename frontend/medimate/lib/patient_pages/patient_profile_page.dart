import 'dart:convert';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../widgets/share_patient_id_button.dart';
import '../widgets/logout_button.dart';

class PatientProfilePage extends StatefulWidget {
  final String patientId;

  const PatientProfilePage({super.key, required this.patientId});

  @override
  State<PatientProfilePage> createState() => _PatientProfilePageState();
}

class _PatientProfilePageState extends State<PatientProfilePage> {
  Map<String, dynamic>? user;
  Map<String, dynamic>? stats;

  bool loading = true;

  static const String baseUrl = "http://10.0.2.2:5000";

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> _addDisease() async {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Disease"),

        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Enter disease name"),
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),

          ElevatedButton(
            onPressed: () async {
              await http.put(
                Uri.parse("$baseUrl/users/${widget.patientId}/add-condition"),
                headers: {"Content-Type": "application/json"},
                body: jsonEncode({"condition": controller.text}),
              );

              Navigator.pop(context);

              loadData();
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  Widget _bar(String month, int value) {
    final double height = (value * 12).toDouble();

    return SizedBox(
      width: 40,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xff4A5568),
            ),
          ),

          const SizedBox(height: 4),

          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            width: 18,
            height: height,
            decoration: BoxDecoration(
              color: const Color(0xff2F80ED),
              borderRadius: BorderRadius.circular(8),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            month,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(0xff718096),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showChangePasswordDialog() async {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

        title: Row(
          children: const [
            Icon(Icons.lock_reset_rounded, color: Color(0xff2F80ED)),
            SizedBox(width: 10),
            Text(
              "Change Password",
              style: TextStyle(
                color: Color(0xff2F80ED),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Current Password",
                labelStyle: const TextStyle(
                  color: Color.fromARGB(255, 115, 168, 238),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 115, 168, 238),
                    width: 2,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: newController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "New Password",
                labelStyle: const TextStyle(
                  color: Color.fromARGB(255, 115, 168, 238),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 115, 168, 238),
                    width: 2,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: confirmController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Confirm Password",
                labelStyle: const TextStyle(
                  color: Color.fromARGB(255, 115, 168, 238),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xff2F80ED),
                    width: 2,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 101, 155, 226),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              // keep your existing code here
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Future<void> loadData() async {
    try {
      final userRes = await http.get(
        Uri.parse("$baseUrl/users/${widget.patientId}"),
      );

      final statsRes = await http.get(
        Uri.parse("$baseUrl/profile-stats/${widget.patientId}"),
      );

      setState(() {
        user = jsonDecode(userRes.body) as Map<String, dynamic>?;
        stats = jsonDecode(statsRes.body) as Map<String, dynamic>?;
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
        user = null;
        stats = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (user == null || stats == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Profile")),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Failed to load profile.'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    loading = true;
                  });
                  loadData();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final patient = (user!['patientInfo'] is Map)
        ? user!['patientInfo'] as Map<String, dynamic>
        : <String, dynamic>{};

    final total = (stats?['total'] is int) ? stats!['total'] as int : 0;

    final remaining = (stats?['remaining'] is int)
        ? stats!['remaining'] as int
        : 0;

    final monthly = List<int>.from(stats?['monthly'] ?? List.filled(12, 0));

    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return Scaffold(
      backgroundColor: const Color(0xffF6F7FB),

      appBar: AppBar(
        title: const Text("Profile"),
        actions: [SharePatientIdButton(patientId: widget.patientId)],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              width: double.infinity,

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: const Color(0xffE8F6FB),
                    child: Text(
                      (user?['firstName'] != null &&
                              user!['firstName'].toString().isNotEmpty)
                          ? user!['firstName'].toString()[0]
                          : '?',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    "${user?['firstName'] ?? ''} ${user?['lastName'] ?? ''}",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  Text(user?['email'] ?? ''),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text(
                    "Medication Progress",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),

                  const SizedBox(height: 20),

                  remaining == 0
                      ? const Icon(
                          Icons.sentiment_very_satisfied,
                          size: 90,
                          color: Colors.green,
                        )
                      : SizedBox(
                          height: 150,
                          width: 150,
                          child: CircularProgressIndicator(
                            value: (total > 0) ? (remaining / total) : 0,
                            strokeWidth: 12,
                          ),
                        ),

                  const SizedBox(height: 10),

                  Text("$remaining remaining of $total medications"),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Prescription Trend",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),

                  const SizedBox(height: 4),

                  const Text(
                    "Monthly medication count",
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    height: 240,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(
                          12,
                          (index) => _bar(months[index], monthly[index]),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: const Color(0xff2F80ED),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),

                      const SizedBox(width: 8),

                      const Text(
                        "Active prescriptions",
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        "Diseases",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),

                      const Spacer(),
                      IconButton(
                        onPressed: _addDisease,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),

                  Wrap(
                    spacing: 8,
                    children: (patient['conditions'] is List)
                        ? List<Widget>.from(
                            (patient['conditions'] as List).map(
                              (e) => Chip(label: Text(e.toString())),
                            ),
                          )
                        : const [],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            ListTile(
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              leading: const Icon(Icons.lock_outline),
              title: const Text("Change Password"),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                _showChangePasswordDialog();
              },
            ),

            const SizedBox(height: 25),

            const LogoutButton(),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
