import 'package:flutter/material.dart';

class StreakCard extends StatelessWidget {
  final int streakDays;
  final String userName;
  final int completedDays;
  final int totalDays;

  const StreakCard({
    super.key,
    required this.streakDays,
    required this.userName,
    required this.completedDays,
    required this.totalDays,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4F8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.local_fire_department_outlined,
            color: Color(0xFF118AB2),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$streakDays-day streak!",
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: Color(0xFF118AB2),
                  ),
                ),
                Text(
                  "Keep it up, $userName",
                  style: const TextStyle(color: Color(0xFF118AB2)),
                ),
              ],
            ),
          ),

          Row(
            children: List.generate(
              totalDays,
              (index) => Container(
                margin: const EdgeInsets.only(left: 4),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: index < completedDays
                      ? const Color(0xFF118AB2)
                      : const Color(0xFFC9DCE3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
