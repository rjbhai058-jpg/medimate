import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../services/notification_service.dart';
import '../services/medication_service.dart';

class AddMedicationPage extends StatefulWidget {
  final String patientId;

  const AddMedicationPage({super.key, required this.patientId});

  @override
  State<AddMedicationPage> createState() => _AddMedicationPageState();
}

class _AddMedicationPageState extends State<AddMedicationPage> {
  final MedicationService _service = MedicationService();

  final TextEditingController medicineController = TextEditingController();

  final TextEditingController dosageController = TextEditingController();

  final TextEditingController instructionsController = TextEditingController();

  String medicationType = "Tablet";

  String selectedFrequency = "Twice Daily";

  bool pushReminders = true;
  bool guardianAlerts = true;
  bool refillReminder = false;
  int durationDays = 14;
  bool isLoading = false;
  bool saveSuccess = false;

  List<TimeOfDay> reminderTimes = [
    const TimeOfDay(hour: 8, minute: 0),
    const TimeOfDay(hour: 20, minute: 0),
  ];

  final List<String> frequencies = [
    "Once Daily",
    "Twice Daily",
    "3x Daily",
    "As Needed",
    "Weekly",
  ];
  final List<int> durationOptions = [3, 5, 7, 10, 14, 21, 30, 60, 90];

  final List<String> medicationTypes = [
    "Tablet",
    "Capsule",
    "Syrup",
    "Injection",
    "Drops",
    "Cream",
    "Other",
  ];

  Future<void> pickTime(int index) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: reminderTimes[index],
    );

    if (picked != null) {
      setState(() {
        reminderTimes[index] = picked;
      });
    }
  }

  String formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;

    final minute = time.minute.toString().padLeft(2, '0');

    final period = time.period == DayPeriod.am ? "AM" : "PM";

    return "$hour:$minute $period";
  }

  void updateDoseCount(String frequency) {
    setState(() {
      selectedFrequency = frequency;

      if (frequency == "Once Daily") {
        reminderTimes = [const TimeOfDay(hour: 8, minute: 0)];
      } else if (frequency == "Twice Daily") {
        reminderTimes = [
          const TimeOfDay(hour: 8, minute: 0),
          const TimeOfDay(hour: 20, minute: 0),
        ];
      } else if (frequency == "3x Daily") {
        reminderTimes = [
          const TimeOfDay(hour: 8, minute: 0),
          const TimeOfDay(hour: 14, minute: 0),
          const TimeOfDay(hour: 20, minute: 0),
        ];
      }
    });
  }

  Future<void> saveMedication() async {
    if (medicineController.text.trim().isEmpty ||
        dosageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    final scheduleTimes = reminderTimes.map((e) => formatTime(e)).toList();

    dynamic createdMedication;

    try {
      createdMedication = await _service.addMedication(
        patientId: widget.patientId,
        medicineName: medicineController.text.trim(),
        dosage: dosageController.text.trim(),
        instructions: instructionsController.text.trim(),
        medicationType: medicationType,
        scheduleTimes: scheduleTimes,
        frequency: selectedFrequency,
        durationDays: durationDays,
        pushReminders: pushReminders,
        guardianAlerts: guardianAlerts,
        refillReminder: refillReminder,
      );
    } catch (e) {
      createdMedication = null;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save medication: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }

    if (createdMedication == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to save medication")),
        );
      }
      return;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Medication added successfully")),
      );

      setState(() {
        saveSuccess = true;
      });
    }

    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      Navigator.pop(context, createdMedication);
    }
  }

  Widget buildFrequencyChip(String title) {
    final selected = selectedFrequency == title;

    return GestureDetector(
      onTap: () => updateDoseCount(title),
      child: Container(
        margin: const EdgeInsets.only(right: 10, bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE6F4FA) : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? const Color(0xFF0E88B5) : Colors.grey.shade300,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: selected ? const Color(0xFF0E88B5) : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget buildReminderCard(int index, TimeOfDay time) {
    return GestureDetector(
      onTap: () => pickTime(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF6FB),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF7CC5E3)),
        ),
        child: Column(
          children: [
            Text(
              "Dose ${index + 1}",
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF0E88B5),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              formatTime(time),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0E88B5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      value: value,
      onChanged: onChanged,
      activeColor: const Color(0xFF0E88B5),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Add medication",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),

      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Medication name"),
                const SizedBox(height: 8),

                TextField(
                  controller: medicineController,
                  decoration: InputDecoration(
                    hintText: "Metformin",
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: dosageController,
                        decoration: InputDecoration(
                          labelText: "Dosage",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: DropdownButtonFormField(
                        value: medicationType,
                        items: medicationTypes
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            medicationType = value!;
                          });
                        },
                        decoration: InputDecoration(
                          labelText: "Form",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                TextField(
                  controller: instructionsController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: "Instructions",
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  "TREATMENT DURATION",
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 12),

                DropdownButtonFormField<int>(
                  value: durationDays,
                  items: durationOptions
                      .map(
                        (days) => DropdownMenuItem(
                          value: days,
                          child: Text("$days Days"),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      durationDays = value!;
                    });
                  },
                  decoration: InputDecoration(
                    labelText: "Duration",
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const Text(
                  "FREQUENCY",
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 12),

                Wrap(children: frequencies.map(buildFrequencyChip).toList()),

                const SizedBox(height: 24),

                const Text(
                  "REMINDER TIMES",
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 14),

                Row(
                  children: List.generate(reminderTimes.length, (index) {
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: index != reminderTimes.length - 1 ? 12 : 0,
                        ),
                        child: buildReminderCard(index, reminderTimes[index]),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 24),

                buildSwitchTile(
                  title: "Push reminders",
                  subtitle: "Get notified when dose is due",
                  value: pushReminders,
                  onChanged: (v) {
                    setState(() {
                      pushReminders = v;
                    });
                  },
                ),

                buildSwitchTile(
                  title: "Guardian alerts",
                  subtitle: "Notify guardian if dose is missed",
                  value: guardianAlerts,
                  onChanged: (v) {
                    setState(() {
                      guardianAlerts = v;
                    });
                  },
                ),

                buildSwitchTile(
                  title: "Refill reminder",
                  subtitle: "Alert when supply runs low",
                  value: refillReminder,
                  onChanged: (v) {
                    setState(() {
                      refillReminder = v;
                    });
                  },
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : saveMedication,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0E88B5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      "Save medication",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (isLoading)
            Container(
              color: Colors.black38,
              child: const Center(child: CircularProgressIndicator()),
            ),

          if (saveSuccess)
            Container(
              color: Colors.white,
              child: Center(
                child: Lottie.network(
                  'https://assets10.lottiefiles.com/packages/lf20_jbrw3hcz.json',
                  repeat: false,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
