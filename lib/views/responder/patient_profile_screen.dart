import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/patient/data/patient_repository.dart';
import '../shared/widgets.dart';

class PatientProfileScreen extends StatefulWidget {
  const PatientProfileScreen({required this.patientId, super.key});

  final String patientId;

  @override
  State<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileScreenState extends State<PatientProfileScreen> {
  late Future<MedicalProfile?> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture =
        context.read<PatientRepository>().findByPatientId(widget.patientId);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    if (user?.isApprovedResponder != true) {
      return ResponderScaffold(
        title: 'Patient profile',
        child: const EmptyState(
          icon: Icons.lock_outline,
          title: 'Access restricted',
          message: 'An approved responder account is required.',
        ),
      );
    }

    return ResponderScaffold(
      title: 'Patient emergency profile',
      child: FutureBuilder<MedicalProfile?>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(36),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            final message = error is FirebaseException
                ? error.message ?? 'Could not load this patient profile.'
                : error.toString();
            return EmptyState(
              icon: Icons.error_outline,
              title: 'Unable to load profile',
              message: message,
            );
          }

          final profile = snapshot.data;
          if (profile == null) {
            return const EmptyState(
              icon: Icons.person_search_outlined,
              title: 'Patient not found',
              message: 'Check the patient ID or scan the QR code again.',
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FormCard(
                title: profile.fullName,
                subtitle: 'Patient ID: ${profile.patientId}',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MedicalField(
                      label: 'Blood group',
                      value: profile.bloodGroup,
                    ),
                    _MedicalField(
                      label: 'Allergies',
                      value: profile.allergies,
                    ),
                    _MedicalField(
                      label: 'Emergency contact 1',
                      value: profile.emergencyContact1,
                      isPhone: true,
                    ),
                    _MedicalField(
                      label: 'Emergency contact 2',
                      value: profile.emergencyContact2,
                      isPhone: true,
                    ),
                    _MedicalField(
                      label: 'Insurance provider',
                      value: profile.insuranceProvider,
                    ),
                    _MedicalField(
                      label: 'Policy number',
                      value: profile.policyNumber,
                    ),
                    _MedicalField(
                      label: 'Medical notes',
                      value: profile.medicalNotes,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Use this information for emergency care and follow your organization’s privacy procedures.',
                style: TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MedicalField extends StatelessWidget {
  const _MedicalField({
    required this.label,
    required this.value,
    this.isPhone = false,
  });

  final String label;
  final String value;
  final bool isPhone;

  @override
  Widget build(BuildContext context) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          SelectableText(
            value,
            style: TextStyle(
              color: isPhone ? AppColors.responderGreen : AppColors.text,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
