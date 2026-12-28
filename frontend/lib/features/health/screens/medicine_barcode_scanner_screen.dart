import 'package:pakistanone/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class MedicineBarcodeScannerScreen extends StatefulWidget {
  const MedicineBarcodeScannerScreen({super.key});

  @override
  State<MedicineBarcodeScannerScreen> createState() =>
      _MedicineBarcodeScannerScreenState();
}

class _MedicineBarcodeScannerScreenState
    extends State<MedicineBarcodeScannerScreen> {
  final MobileScannerController _controller =
      MobileScannerController();

  bool _barcodeDetected = false;

  void _handleBarcode(BarcodeCapture capture) {
    if (_barcodeDetected) return;

    final List<Barcode> barcodes = capture.barcodes;

    if (barcodes.isEmpty) return;

    final String? value = barcodes.first.rawValue;

    if (value == null || value.trim().isEmpty) return;

    _barcodeDetected = true;

    // Return scanned barcode to MedicineScreen.
    Navigator.of(context).pop(value.trim());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B45),
        foregroundColor: Colors.white,
        title: const AppText(
          'Scan Medicine Barcode',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: MobileScanner(
              controller: _controller,
              onDetect: _handleBarcode,
            ),
          ),

          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.18),
                ),
              ),
            ),
          ),

          Center(
            child: Container(
              width: 290,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: Colors.white,
                  width: 3,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.qr_code_scanner_rounded,
                  color: Colors.white,
                  size: 48,
                ),
              ),
            ),
          ),

          Positioned(
            left: 24,
            right: 24,
            bottom: 45,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const AppText(
                'Place the medicine barcode inside the box. '
                'The barcode will be detected automatically.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}