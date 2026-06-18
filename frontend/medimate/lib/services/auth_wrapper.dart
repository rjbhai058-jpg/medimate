import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../screens/doctor_home_page.dart';
import '../screens/guardian_shell.dart';
import '../screens/welcome_screen.dart';
import '../screens/patient_shell.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final AuthService authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: authService.getLoggedInUser(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // No user stored → Welcome Screen
        if (!snapshot.hasData || snapshot.data == null) {
          print("AUTH WRAPPER -> OPENING WELCOME SCREEN");
          return const WelcomeScreen();
        }

        final user = snapshot.data!;
        print("AUTH WRAPPER -> USER FOUND: ${user["role"]}");

        switch (user["role"]) {
          case "doctor":
            return DoctorDashboardPage(user: user);

          case "guardian":
            return GuardianShell(user: user);

          default:
            return PatientShell(user: user);
        }
      },
    );
  }
}
