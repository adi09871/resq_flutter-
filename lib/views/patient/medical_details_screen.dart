import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../shared/widgets.dart';

class MedicalDetailsScreen extends StatelessWidget {
  const MedicalDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please complete your medical profile first.'),
            ),
          );
        }
      },
      child: PatientScaffold(
        title: 'Your medical profile',
        child: FormCard(
          title: 'Emergency details',
          subtitle:
              'Add the information responders may need in an emergency.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('Basic information'),
              const SizedBox(height: 12),
              const AppTextField(label: 'Full name *', hint: 'Required'),
              const SizedBox(height: 14),
              const AppTextField(label: 'Blood group *', hint: 'e.g. O+, A-'),
              const SizedBox(height: 14),
              const AppTextField(
                label: 'Allergies',
                hint: 'List known allergies',
                maxLines: 2,
              ),
              const SizedBox(height: 22),
              const SectionLabel('Insurance (optional)'),
              const SizedBox(height: 12),
              const AppTextField(
                label: 'Insurance provider',
                hint: 'Provider name',
              ),
              const SizedBox(height: 14),
              const AppTextField(label: 'Policy number', hint: 'Policy number'),
              const SizedBox(height: 22),
              const SectionLabel('Emergency contacts'),
              const SizedBox(height: 12),
              const AppTextField(
                label: 'Emergency contact 1 *',
                hint: 'Phone number',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 14),
              const AppTextField(
                label: 'Emergency contact 2',
                hint: 'Phone number',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 14),
              const AppTextField(
                label: 'Medical notes',
                hint: 'Other important information',
                maxLines: 3,
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Save & generate QR',
                onPressed: () => context.go(RouteNames.qrHome),
              ),
              const SizedBox(height: 9),
              const Text(
                'Profile saving will be connected when account services are added.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.mutedText, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
