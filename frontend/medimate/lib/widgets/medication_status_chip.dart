import 'package:flutter/material.dart';

class MedicationStatusChip extends StatelessWidget {
  final String status;

  const MedicationStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;

    switch (status.toLowerCase()) {
      case "taken":
        bgColor = const Color(0xffEAF7F1);
        textColor = const Color(0xff4F9D79);
        break;

      case "missed":
        bgColor = const Color(0xffFBEDED);
        textColor = const Color(0xffB05B5B);
        break;

      default:
        bgColor = const Color(0xffF2F2F2);
        textColor = const Color(0xff7A7A7A);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
