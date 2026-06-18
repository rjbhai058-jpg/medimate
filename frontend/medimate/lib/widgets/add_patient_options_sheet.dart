import 'package:flutter/material.dart';

class AddPatientOptionsSheet extends StatelessWidget {
  final VoidCallback onScanQr;
  final VoidCallback onManualEntry;

  const AddPatientOptionsSheet({
    super.key,
    required this.onScanQr,
    required this.onManualEntry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(50),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            "Add Patient",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 24),

          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xffE7F8F2),
              child: Icon(
                Icons.qr_code_scanner_rounded,
                color: Color(0xff2F9D7E),
              ),
            ),
            title: const Text("Scan QR Code"),
            subtitle: const Text("Scan patient's QR code"),
            onTap: onScanQr,
          ),

          const SizedBox(height: 10),

          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xffF5F5F5),
              child: Icon(Icons.keyboard_alt_outlined, color: Colors.black87),
            ),
            title: const Text("Enter ID Manually"),
            subtitle: const Text("Type patient ID yourself"),
            onTap: onManualEntry,
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
