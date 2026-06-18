import 'package:flutter/material.dart';

import '../widgets/user_header.dart';
import '../widgets/logout_button.dart';
import '../widgets/guardian_patients_widget.dart';
import 'change_password_page.dart';
import 'remove_patient_page.dart';

class GuardianProfilePage extends StatelessWidget {
  final Map<String, dynamic> user;

  const GuardianProfilePage({super.key, required this.user});

  Widget profileTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = Colors.black87,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget profileInfoCard(Map<String, dynamic> user) {
    final guardianInfo = user["guardianInfo"] ?? {};

    Widget item(String title, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Profile Information",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),

          const SizedBox(height: 10),

          item("Email", user["email"] ?? ""),

          Divider(color: Colors.grey.shade200),

          item("Phone Number", guardianInfo["phoneNumber"] ?? ""),

          Divider(color: Colors.grey.shade200),

          item("Relationship", guardianInfo["relationshipToPatient"] ?? ""),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF6F7FB),

      body: SafeArea(
        child: Column(
          children: [
            UserHeader(
              title: "Guardian Profile",
              name: "${user["firstName"]} ${user["lastName"]}",
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    profileInfoCard(user),

                    const SizedBox(height: 20),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Linked Patients",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),

                          const SizedBox(height: 16),

                          GuardianPatientsWidget(guardianId: user["_id"]),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                    profileTile(
                      icon: Icons.lock_outline,
                      title: "Change Password",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ChangePasswordPage(userId: user["_id"]),
                          ),
                        );
                      },
                    ),

                    profileTile(
                      icon: Icons.person_remove,
                      iconColor: Colors.red,
                      title: "Remove Patients",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                RemovePatientPage(guardianId: user["_id"]),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 30),

                    const LogoutButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
