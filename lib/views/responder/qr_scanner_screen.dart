import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../shared/widgets.dart';

class QrScannerScreen extends StatelessWidget {
  const QrScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponderScaffold(
      title: 'Scan patient QR',
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 360,
            decoration: BoxDecoration(
              color: const Color(0xFF15251B),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.qr_code_scanner,
                  color: Colors.white,
                  size: 76,
                ),
                const SizedBox(height: 18),
                const Text(
                  'Camera preview',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Scanner integration is not configured',
                  style: TextStyle(color: Colors.white.withOpacity(.75)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Position the patient QR code inside the frame.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.mutedText),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.keyboard),
            label: const Text('Enter patient ID instead'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.responderGreen,
              minimumSize: const Size.fromHeight(50),
            ),
          ),
        ],
      ),
    );
  }
}
