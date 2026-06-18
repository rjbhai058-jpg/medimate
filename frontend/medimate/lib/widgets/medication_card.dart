import 'package:flutter/material.dart';
import '../../models/medication_model.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

class MedicationCard extends StatelessWidget {
  final MedicationApiModel medication;

  /// Future MedicationLog support
  final VoidCallback? onMarkTaken;

  const MedicationCard({super.key, required this.medication, this.onMarkTaken});

  IconData getMedicationIcon() {
    switch (medication.medicationType.toLowerCase()) {
      case "tablet":
        return Symbols.tablet;

      case "capsule":
        return Symbols.pill;

      case "syrup":
        return Symbols.liquor;

      case "injection":
        return Symbols.syringe;

      case "drops":
        return Symbols.water_drop;

      case "cream":
        return Symbols.spa;

      default:
        return Icons.medication_outlined;
    }
  }

  Color getMedicationColor() {
    switch (medication.medicationType.toLowerCase()) {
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

  Color getMedicationBackgroundColor() {
    return getMedicationColor().withOpacity(0.12);
  }

  bool get isTaken => medication.status.toLowerCase() == "taken";

  bool get isMissed => medication.status.toLowerCase() == "missed";

  @override
  Widget build(BuildContext context) {
    final accent = getMedicationColor();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: getMedicationBackgroundColor(),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              getMedicationIcon(),
              color: accent,
              size: 30,
              weight: 700,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medication.medicineName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  "${medication.dosage} • ${medication.medicationType}",
                  style: const TextStyle(fontSize: 16, color: Colors.black54),
                ),

                const SizedBox(height: 4),

                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: Colors.grey),

                    const SizedBox(width: 4),

                    Expanded(
                      child: Text(
                        "${medication.scheduleTimes.isNotEmpty ? medication.scheduleTimes.join(", ") : "--:--"} · ${medication.status}",
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.grey,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          PopupMenuButton<String>(
            enabled: !isTaken,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),

            onSelected: (value) {
              if (value == "taken") {
                onMarkTaken?.call();
              }
            },

            itemBuilder: (_) => [
              if (!isTaken)
                const PopupMenuItem(
                  value: "taken",
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green),

                      SizedBox(width: 8),

                      Text("Mark as Taken"),
                    ],
                  ),
                ),
            ],

            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,

                color: isTaken
                    ? const Color(0xFFE7F6EF)
                    : isMissed
                    ? const Color(0xFFFFF0F0)
                    : Colors.grey.shade100,

                border: Border.all(
                  color: isTaken
                      ? Colors.green.shade200
                      : isMissed
                      ? Colors.red.shade200
                      : Colors.grey.shade300,
                ),
              ),

              child: Icon(
                isTaken
                    ? Icons.check
                    : isMissed
                    ? Icons.close
                    : Icons.keyboard_arrow_down,

                color: isTaken
                    ? Colors.green
                    : isMissed
                    ? Colors.red
                    : Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
