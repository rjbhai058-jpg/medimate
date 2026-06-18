import 'package:flutter/material.dart';
import '../widgets/streak_card.dart';
import '../widgets/progress_section.dart';
import '../widgets/medication_section.dart';
import '../services/medication_service.dart';
import '../../models/medication_model.dart';

class PatientHomePage extends StatefulWidget {
  final Map<String, dynamic> user;

  const PatientHomePage({super.key, required this.user});

  @override
  State<PatientHomePage> createState() => _PatientHomePageState();
}

class _PatientHomePageState extends State<PatientHomePage> {
  final MedicationService _service = MedicationService();

  late Future<List<MedicationApiModel>> medicationsFuture;

  @override
  void initState() {
    super.initState();

    medicationsFuture = _service.getPatientMedications(widget.user["_id"]);
  }

  @override
  Widget build(BuildContext context) {
    final int takenToday = 2;
    final int totalToday = 4;

    final int weeklyAdherence = 87;
    final int weeklyChange = 4;

    final firstName = widget.user["firstName"] ?? "";

    final lastName = widget.user["lastName"] ?? "";

    final initials =
        "${firstName.isNotEmpty ? firstName[0] : ""}"
        "${lastName.isNotEmpty ? lastName[0] : ""}";

    final streakDays = 5;
    final completedDays = 6;
    final totalDays = 7;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: "Good morning,\n",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextSpan(
                              text: "$firstName $lastName",
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 6),
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: const Color(0xFFE6F4FA),
                      child: Text(
                        initials.toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFF118AB2),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                StreakCard(
                  streakDays: streakDays,
                  userName: firstName,
                  completedDays: completedDays,
                  totalDays: totalDays,
                ),

                ProgressSection(
                  takenToday: takenToday,
                  totalToday: totalToday,
                  weeklyAdherence: weeklyAdherence,
                  weeklyChange: weeklyChange,
                ),

                const SizedBox(height: 24),

                FutureBuilder<List<MedicationApiModel>>(
                  future: medicationsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const SizedBox();
                    }

                    return MedicationSection(
                      medications: snapshot.data!,
                      patientId: widget.user["_id"],
                      onMedicationAdded: (med) {
                        setState(() {
                          medicationsFuture = _service.getPatientMedications(
                            widget.user["_id"],
                          );
                        });
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
