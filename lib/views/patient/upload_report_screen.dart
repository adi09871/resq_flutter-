import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/ui_helpers.dart';
import '../shared/widgets.dart';

class UploadReportScreen extends StatelessWidget {
  const UploadReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PatientScaffold(
      title: 'Medical reports',
      child: FormCard(
        title: 'Add a report',
        subtitle: 'Attach a medical document to your profile.',
        child: Column(
          children: [
            const AppTextField(label: 'Report name', hint: 'e.g. Blood test'),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () => showUiNotice(
                context,
                'File picker will be enabled when upload services are added.',
              ),
              icon: const Icon(Icons.attach_file),
              label: const Text('Choose image or PDF'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'Upload report',
              onPressed: () => showUiNotice(
                context,
                'Report upload will be enabled when storage services are added.',
              ),
            ),
            const SizedBox(height: 28),
            const EmptyState(
              icon: Icons.description_outlined,
              title: 'No reports to show',
              message:
                  'Your reports will appear here after report storage is connected.',
            ),
            const SizedBox(height: 12),
            const Text(
              'Your health documents are private.',
              style: TextStyle(color: AppColors.mutedText, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
