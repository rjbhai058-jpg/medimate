import 'package:flutter/material.dart';
import '../../models/medication_model.dart';
import '../../services/medication_service.dart';
import '../patient_pages/patient_meds_page.dart';
import 'medication_card.dart';

class MedicationSection extends StatefulWidget {
  final List<MedicationApiModel> medications;
  final String patientId;
  final Function(MedicationApiModel)? onMedicationAdded;

  const MedicationSection({
    super.key,
    required this.medications,
    required this.patientId,
    this.onMedicationAdded,
  });

  @override
  State<MedicationSection> createState() => _MedicationSectionState();
}

class _MedicationSectionState extends State<MedicationSection> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Today's Medications",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),

              TextButton(
                onPressed: () async {
                  final added = await Navigator.push<MedicationApiModel?>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: const Text("All Medications")),
                        body: PatientMedsPage(patientId: widget.patientId),
                      ),
                    ),
                  );

                  if (added != null) {
                    widget.onMedicationAdded?.call(added);
                  }
                },
                child: const Text(
                  "View All",
                  style: TextStyle(
                    color: Color(0xFF118AB2),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          ...widget.medications.map((medication) {
            Future<void> markTaken() async {
              final success = await MedicationService().markMedicationTaken(
                medication.id,
              );

              if (!mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    success
                        ? "Marked as taken"
                        : "Unable to mark medication as taken",
                  ),
                ),
              );

              if (success) {
                setState(() {
                  medication.status = "taken";
                });
              }
            }

            return MedicationCard(
              medication: medication,
              onMarkTaken: markTaken,
            );
          }),
        ],
      ),
    );
  }
}
