import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/constants/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/ui_helpers.dart';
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

  @override
  Widget build(BuildContext context) {
    return ResponderScaffold(
      title: 'Responder portal',
      actions: [
        IconButton(
          tooltip: 'Sign out',
          onPressed: () => context.go(RouteNames.login),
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
                DateFormat('hh:mm:ss a').format(_now),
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
                  decoration: const InputDecoration(
                    labelText: 'Patient ID',
                    hintText: 'Enter patient ID',
                    prefixIcon: Icon(Icons.person_search_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                PrimaryButton(
                  label: 'Look up patient',
                  color: AppColors.responderGreen,
                  onPressed: () => showUiNotice(
                    context,
                    'Patient lookup will be enabled when patient data services are added.',
                  ),
                ),
                const SizedBox(height: 14),
                const EmptyState(
                  icon: Icons.person_search_outlined,
                  title: 'No patient selected',
                  message:
                      'Patient details will appear here after lookup services are connected.',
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
