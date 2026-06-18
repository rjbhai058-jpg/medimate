import 'package:flutter/material.dart';
import 'progress_stat_card.dart';

class ProgressSection extends StatelessWidget {
  final int takenToday;
  final int totalToday;
  final int weeklyAdherence;
  final int weeklyChange;

  const ProgressSection({
    super.key,
    required this.takenToday,
    required this.totalToday,
    required this.weeklyAdherence,
    required this.weeklyChange,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        children: [
          ProgressStatCard(
            icon: Icons.check,
            title: "Today's progress",
            value: "$takenToday/$totalToday",
            subtitle: "${totalToday - takenToday} remaining",
          ),

          const SizedBox(width: 12),

          ProgressStatCard(
            icon: Icons.bar_chart_outlined,
            title: "Weekly adherence",
            value: "$weeklyAdherence%",
            subtitle: "+$weeklyChange% vs last week",
          ),
        ],
      ),
    );
  }
}
