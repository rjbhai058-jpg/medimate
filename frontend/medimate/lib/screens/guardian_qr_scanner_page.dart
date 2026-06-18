import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class GuardianQrScannerPage extends StatefulWidget {
  final Function(String patientId) onScanned;

  const GuardianQrScannerPage({super.key, required this.onScanned});

  @override
  State<GuardianQrScannerPage> createState() => _GuardianQrScannerPageState();
}

class _GuardianQrScannerPageState extends State<GuardianQrScannerPage> {
  bool scanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan Patient QR")),
      body: MobileScanner(
        onDetect: (capture) {
          if (scanned) return;

          final barcode = capture.barcodes.first;

          final value = barcode.rawValue;

          if (value == null) return;

          scanned = true;

          widget.onScanned(value);

          Navigator.pop(context);
        },
      ),
    );
  }
}
