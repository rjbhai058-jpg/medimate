import 'package:flutter/material.dart';

import '../../models/medication_model.dart';
import '../../services/medication_service.dart';
import 'medication_card.dart';

class MedicationTabsWidget extends StatefulWidget {
  final String title;
  final List<MedicationApiModel> medications;

  const MedicationTabsWidget({
    super.key,
    required this.title,
    required this.medications,
  });

  @override
  State<MedicationTabsWidget> createState() => _MedicationTabsWidgetState();
}

class _MedicationTabsWidgetState extends State<MedicationTabsWidget>
    with SingleTickerProviderStateMixin {
  final MedicationService _service = MedicationService();

  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);
  }

  Future<void> _markAsTaken(MedicationApiModel medication) async {
    final success = await _service.markMedicationTaken(medication.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? "Marked as taken" : "Unable to mark medication as taken",
        ),
      ),
    );

    if (success) {
      setState(() {
        medication.status = "taken";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.medications;

    final now = TimeOfDay.now();

    bool isMissed(MedicationApiModel med) {
      if (med.scheduleTimes.isEmpty) return false;

      try {
        final timeParts = med.scheduleTimes.first.split(":");

        final hour = int.parse(timeParts[0]);

        final minute = int.parse(
          timeParts[1].replaceAll(RegExp(r'[^0-9]'), ''),
        );

        final scheduledMinutes = (hour * 60) + minute;

        final currentMinutes = (now.hour * 60) + now.minute;

        return currentMinutes > scheduledMinutes;
      } catch (_) {
        return false;
      }
    }

    final upcoming = all.where((m) {
      return !isMissed(m);
    }).toList();

    final missed = all.where((m) {
      return isMissed(m);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 12),

        Container(
          height: 42,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),

          child: TabBar(
            controller: _tabController,

            indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
            ),

            labelColor: Colors.black,
            unselectedLabelColor: Colors.grey,

            dividerColor: Colors.transparent,

            labelStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),

            unselectedLabelStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),

            tabs: [
              Tab(text: "All (${all.length})"),

              Tab(text: "Upcoming (${upcoming.length})"),

              Tab(text: "Missed (${missed.length})"),
            ],
          ),
        ),

        const SizedBox(height: 12),

        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildList(all),

              _buildList(upcoming),

              _buildList(missed),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildList(List<MedicationApiModel> meds) {
    if (meds.isEmpty) {
      return const Center(child: Text("No medications found"));
    }

    return ListView.builder(
      itemCount: meds.length,
      itemBuilder: (_, index) {
        return MedicationCard(
          medication: meds[index],
          onMarkTaken: () => _markAsTaken(meds[index]),
        );
      },
    );
  }
}
