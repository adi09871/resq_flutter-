import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../core/constants/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/patient/data/patient_repository.dart';
import '../shared/widgets.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final _scannerController = MobileScannerController();
  bool _isOpeningPatient = false;
  String? _cameraError;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isOpeningPatient) return;
    String? payload;
    for (final barcode in capture.barcodes) {
      if (barcode.rawValue != null) {
        payload = barcode.rawValue;
        break;
      }
    }
    if (payload == null) return;

    final patientUid = PatientRepository.uidFromQrPayload(payload);
    if (patientUid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This is not a valid ResQ patient QR.')),
      );
      return;
    }

    setState(() => _isOpeningPatient = true);
    await _scannerController.stop();
    if (!mounted) return;
    await context.push('${RouteNames.patientLookup}/$patientUid');
    if (!mounted) return;
    setState(() => _isOpeningPatient = false);
    await _scannerController.start();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    if (user?.isApprovedResponder != true) {
      return ResponderScaffold(
        title: 'Scan patient QR',
        child: const EmptyState(
          icon: Icons.lock_outline,
          title: 'Access restricted',
          message:
              'An approved responder account is required to scan patients.',
        ),
      );
    }

    return ResponderScaffold(
      title: 'Scan patient QR',
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              width: double.infinity,
              height: 360,
              child: MobileScanner(
                controller: _scannerController,
                onDetect: _onDetect,
                onDetectError: (error, stackTrace) {
                  if (mounted) setState(() => _cameraError = error.toString());
                },
                errorBuilder: (context, error, child) => ColoredBox(
                  color: const Color(0xFF15251B),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _cameraError ??
                            'Camera unavailable. Allow camera access in your device settings and try again.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
                overlayBuilder: (context, constraints) => Center(
                  child: Container(
                    width: 230,
                    height: 230,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white, width: 3),
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Position a ResQ patient QR code inside the frame.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.mutedText),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => context.go(RouteNames.responderHome),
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
