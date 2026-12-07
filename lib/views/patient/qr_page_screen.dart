import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/constants/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/ui_helpers.dart';
import '../../features/auth/domain/app_user.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/patient/data/patient_repository.dart';
import '../shared/widgets.dart';
import 'widgets/resq_chatbot_dialog.dart';
import 'widgets/user_profile_dialog.dart';

class QrPageScreen extends StatelessWidget {
  const QrPageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    if (user == null || user.role != AppRole.patient) {
      return PatientScaffold(
        title: 'ResQ',
        child: const EmptyState(
          icon: Icons.lock_outline,
          title: 'Sign in required',
          message: 'Sign in to view your emergency QR.',
        ),
      );
    }

    return PatientScaffold(
      title: 'ResQ',
      actions: [
        IconButton(
          tooltip: 'Profile',
          onPressed: () => showUserProfileDialog(context),
          icon: const CircleAvatar(
            backgroundColor: Colors.white,
            child: Icon(Icons.person_outline, color: AppColors.primaryRed),
          ),
        ),
      ],
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryRed,
        foregroundColor: Colors.white,
        tooltip: 'Open ResQ assistant',
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => const ResQChatbotDialog(),
        ),
        child: const Icon(Icons.chat_bubble_outline),
      ),
      child: Column(
        children: [
          Card(
            color: Colors.white,
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Icon(Icons.qr_code_2, color: AppColors.primaryRed),
                      SizedBox(width: 8),
                      Text(
                        'Your emergency QR',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFF0DADA)),
                    ),
                    child: QrImageView(
                      data: PatientRepository.qrPayloadForUid(user.uid),
                      size: 210,
                      backgroundColor: Colors.white,
                      eyeStyle: QrEyeStyle(color: AppColors.text),
                      dataModuleStyle: QrDataModuleStyle(color: AppColors.text),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Patient ID: ${PatientRepository.patientIdForUid(user.uid)}',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.mutedText, fontSize: 12),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => showUiNotice(
                            context,
                            'QR export will be enabled when file services are added.',
                          ),
                          icon: const Icon(Icons.download_outlined),
                          label: const Text('Save image'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => showUiNotice(
                            context,
                            'PDF export will be enabled when file services are added.',
                          ),
                          icon: const Icon(Icons.picture_as_pdf_outlined),
                          label: const Text('Print card'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primaryRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeading(
            title: 'Health tools',
            subtitle: 'Keep important health information together.',
          ),
          const SizedBox(height: 12),
          ActionTile(
            icon: Icons.edit_note,
            title: 'Edit medical profile',
            subtitle: 'Update your emergency details',
            onTap: () => context.push(RouteNames.medicalDetails),
          ),
          const SizedBox(height: 10),
          ActionTile(
            icon: Icons.folder_open_outlined,
            title: 'Medical reports',
            subtitle: 'View and manage your reports',
            onTap: () => context.push(RouteNames.uploadReport),
          ),
          const SizedBox(height: 10),
          ActionTile(
            icon: Icons.favorite_border,
            title: 'Vitals tracker',
            subtitle: 'Record blood pressure, sugar and heart rate',
            onTap: () => context.push(RouteNames.vitalsTracker),
          ),
        ],
      ),
    );
  }
}
