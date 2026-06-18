import 'package:flutter/material.dart';

import '../services/medication_service.dart';
import '../../models/medication_model.dart';
import '../widgets/medication_card.dart';
import 'add_medication_page.dart';

class PatientMedsPage extends StatefulWidget {
  final String patientId;

  const PatientMedsPage({super.key, required this.patientId});

  @override
  State<PatientMedsPage> createState() => _PatientMedsPageState();
}

class _PatientMedsPageState extends State<PatientMedsPage> {
  final MedicationService _service = MedicationService();

  late Future<List<MedicationApiModel>> medicationsFuture;
  MedicationApiModel? _lastAddedMedication;

  @override
  void initState() {
    super.initState();

    medicationsFuture = _service.getPatientMedications(widget.patientId);
  }

  Future<void> _markAsTaken(
    List<MedicationApiModel> medications,
    int index,
  ) async {
    final medication = medications[index];
    final success = await _service.markMedicationTaken(medication.id);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success ? "Marked as taken" : "Unable to mark medication as taken",
          ),
        ),
      );
    }

    if (success) {
      setState(() {
        medication.status = "taken";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, _lastAddedMedication);
        return false;
      },
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final added = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          AddMedicationPage(patientId: widget.patientId),
                    ),
                  );

                  if (added != null) {
                    _lastAddedMedication = added as MedicationApiModel?;
                    setState(() {
                      medicationsFuture = _service.getPatientMedications(
                        widget.patientId,
                      );
                    });
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text(
                  "Add Medication",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: const Color(0xFFE53935),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: FutureBuilder<List<MedicationApiModel>>(
                future: medicationsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error: ${snapshot.error}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  if (!snapshot.hasData ||
                      snapshot.data == null ||
                      snapshot.data!.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 30,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.medication_outlined,
                            size: 48,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text(
                            "No medications currently",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final medications = snapshot.data!;

                  return ListView.builder(
                    itemCount: medications.length,
                    itemBuilder: (context, index) {
                      return MedicationCard(
                        medication: medications[index],
                        onMarkTaken: () => _markAsTaken(medications, index),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
