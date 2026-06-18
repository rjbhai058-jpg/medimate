import 'package:flutter/material.dart';

import '../services/medication_service.dart';
import '../../models/medication_model.dart';

class PatientSchedulePage extends StatefulWidget {
  final String patientId;

  const PatientSchedulePage({super.key, required this.patientId});

  @override
  State<PatientSchedulePage> createState() => _PatientSchedulePageState();
}

class _PatientSchedulePageState extends State<PatientSchedulePage> {
  final MedicationService _service = MedicationService();

  late Future<List<MedicationApiModel>> medicationsFuture;

  DateTime selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();

    medicationsFuture = _service.getPatientMedications(widget.patientId);
  }

  List<DateTime> getCurrentWeek() {
    final now = selectedDate;

    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));

    return List.generate(7, (index) => startOfWeek.add(Duration(days: index)));
  }

  bool hasMedicationOnDay(List<MedicationApiModel> medications, DateTime day) {
    return medications.any((med) => isMedicationActive(med, day));
  }

  bool isMedicationActive(MedicationApiModel medication, DateTime day) {
    if (medication.startDate == null) {
      return true;
    }

    final selectedDay = DateTime(day.year, day.month, day.day);

    final startDay = DateTime(
      medication.startDate!.year,
      medication.startDate!.month,
      medication.startDate!.day,
    );

    final endDay = startDay.add(Duration(days: medication.durationDays - 1));

    return !selectedDay.isBefore(startDay) && !selectedDay.isAfter(endDay);
  }

  String dayName(DateTime date) {
    const days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

    return days[date.weekday - 1];
  }

  IconData getMedicationIcon(String type) {
    switch (type.toLowerCase()) {
      case "tablet":
        return Icons.medication;

      case "capsule":
        return Icons.medication;

      case "syrup":
        return Icons.local_drink;

      case "injection":
        return Icons.vaccines;

      case "drops":
        return Icons.water_drop;

      case "cream":
        return Icons.spa;

      default:
        return Icons.medication_outlined;
    }
  }

  Color getMedicationColor(String type) {
    switch (type.toLowerCase()) {
      case "tablet":
        return const Color(0xFF2DA8D8);

      case "capsule":
        return const Color(0xFF8E44AD);

      case "syrup":
        return const Color(0xFF16A085);

      case "injection":
        return const Color(0xFFE53935);

      case "drops":
        return const Color(0xFF1ABC9C);

      case "cream":
        return const Color(0xFFF39C12);

      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final week = getCurrentWeek();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Medication Schedule",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        selectedDate = selectedDate.subtract(
                          const Duration(days: 7),
                        );
                      });
                    },
                    icon: const Icon(Icons.chevron_left),
                  ),

                  Text(
                    "${selectedDate.month}/${selectedDate.year}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      setState(() {
                        selectedDate = selectedDate.add(
                          const Duration(days: 7),
                        );
                      });
                    },
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              FutureBuilder<List<MedicationApiModel>>(
                future: medicationsFuture,
                builder: (context, snapshot) {
                  final allMeds = snapshot.data ?? [];

                  return Row(
                    children: week.map((day) {
                      final selected =
                          day.day == selectedDate.day &&
                          day.month == selectedDate.month &&
                          day.year == selectedDate.year;

                      final hasMedication =
                          snapshot.hasData && hasMedicationOnDay(allMeds, day);

                      return Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedDate = day;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFF118AB2)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              children: [
                                hasMedication
                                    ? Align(
                                        alignment: Alignment.centerLeft,
                                        child: Container(
                                          width: 8,
                                          height: 8,
                                          margin: const EdgeInsets.only(
                                            left: 6,
                                            bottom: 6,
                                          ),
                                          decoration: const BoxDecoration(
                                            color: Color.fromARGB(
                                              255,
                                              94,
                                              138,
                                              234,
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      )
                                    : const SizedBox(height: 14),

                                Text(
                                  dayName(day),
                                  style: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  day.day.toString(),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: selected
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 20),

              Expanded(
                child: FutureBuilder<List<MedicationApiModel>>(
                  future: medicationsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text("No medications scheduled"),
                      );
                    }

                    final activeMeds = snapshot.data!
                        .where((med) => isMedicationActive(med, selectedDate))
                        .toList();

                    final schedule = <Map<String, dynamic>>[];

                    for (final med in activeMeds) {
                      for (final time in med.scheduleTimes) {
                        schedule.add({"time": time, "medication": med});
                      }
                    }

                    schedule.sort((a, b) => a["time"].compareTo(b["time"]));

                    return ListView.builder(
                      itemCount: schedule.length,
                      itemBuilder: (context, index) {
                        final med =
                            schedule[index]["medication"] as MedicationApiModel;

                        final time = schedule[index]["time"];

                        final color = getMedicationColor(med.medicationType);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  getMedicationIcon(med.medicationType),
                                  color: color,
                                ),
                              ),

                              const SizedBox(width: 14),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      med.medicineName,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),

                                    Text(
                                      "${med.dosage} • ${med.medicationType}",
                                      style: const TextStyle(
                                        color: Colors.grey,
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    Text(
                                      time,
                                      style: const TextStyle(
                                        color: Color(0xFF118AB2),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
