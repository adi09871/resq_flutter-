import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/patient/data/patient_repository.dart';
import '../shared/widgets.dart';

class ResponderHomeScreen extends StatefulWidget {
  const ResponderHomeScreen({super.key});

  @override
  State<ResponderHomeScreen> createState() => _ResponderHomeScreenState();
}

class _ResponderHomeScreenState extends State<ResponderHomeScreen> {
  final _patientIdController = TextEditingController();
  late DateTime _now;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _patientIdController.dispose();
    super.dispose();
  }

  void _lookupPatient() {
    final uid = PatientRepository.uidFromLookup(_patientIdController.text);
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid ResQ patient ID.')),
      );
      return;
    }
    context.push('${RouteNames.patientLookup}/$uid');
  }

  Future<void> _signOut() async {
    try {
      await context.read<AuthController>().signOut();
      if (mounted) context.go(RouteNames.roleSelection);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sign out failed: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    if (user?.isApprovedResponder != true) {
      return ResponderScaffold(
        title: 'Responder portal',
        child: EmptyState(
          icon: Icons.lock_outline,
          title: 'Responder access required',
          message:
              'Sign in with an approved responder account to access patient records.',
        ),
      );
    }

    return ResponderScaffold(
      title: 'Responder portal',
      actions: [
        IconButton(
          tooltip: 'Sign out',
          onPressed: _signOut,
          icon: const Icon(Icons.logout),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            color: AppColors.responderGreen,
            elevation: 0,
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.white24,
                child: Icon(Icons.health_and_safety, color: Colors.white),
              ),
              title: const Text(
                'Emergency response',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                '${user?.displayName ?? 'Responder'} · '
                '${user?.responderId ?? ''}\n'
                '${DateFormat('hh:mm:ss a').format(_now)}',
                style: const TextStyle(color: Colors.white),
              ),
              trailing: const Icon(Icons.circle, color: Color(0xFF9FFFC3)),
            ),
          ),
          const SizedBox(height: 18),
          ActionTile(
            icon: Icons.qr_code_scanner,
            title: 'Scan patient QR',
            subtitle: 'Open the camera scanner',
            color: AppColors.responderGreen,
            onTap: () => context.push(RouteNames.qrScanner),
          ),
          const SizedBox(height: 18),
          FormCard(
            title: 'Patient lookup',
            subtitle: 'Enter a patient ID to find their emergency profile.',
            child: Column(
              children: [
                TextField(
                  controller: _patientIdController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _lookupPatient(),
                  decoration: const InputDecoration(
                    labelText: 'Patient ID',
                    hintText: 'Enter patient ID or scan a QR',
                    prefixIcon: Icon(Icons.person_search_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                PrimaryButton(
                  label: 'Look up patient',
                  color: AppColors.responderGreen,
                  onPressed: _lookupPatient,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeading(
            title: 'Instructions',
            subtitle:
                'Scan the patient QR or enter their ID to view emergency details.',
          ),
        ],
      ),
    );
  }
}
