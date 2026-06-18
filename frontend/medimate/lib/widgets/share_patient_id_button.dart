import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class SharePatientIdButton extends StatelessWidget {
  final String patientId;

  const SharePatientIdButton({super.key, required this.patientId});

  void _showQr(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.qr_code_2_rounded,
                size: 40,
                color: Color(0xff2F80ED),
              ),

              const SizedBox(height: 12),

              const Text(
                "Share Your ID",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              QrImageView(data: patientId, version: QrVersions.auto, size: 220),

              const SizedBox(height: 15),

              const SizedBox(height: 10),

              const Text(
                "Doctors and caretakers can scan this QR code to get your Patient ID.",
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => _showQr(context),
      icon: const Icon(Icons.qr_code_2_rounded, color: Color(0xff2F80ED)),
      label: const Text(
        "Share ID",
        style: TextStyle(color: Color(0xff2F80ED), fontWeight: FontWeight.w600),
      ),
    );
  }
}
