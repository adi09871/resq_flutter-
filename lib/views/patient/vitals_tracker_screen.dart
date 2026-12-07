import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../shared/widgets.dart';

class VitalsTrackerScreen extends StatelessWidget {
  const VitalsTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PatientScaffold(
      title: 'Vitals tracker',
      child: Column(
        children: [
          Card(
            color: Colors.white,
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeading(
                    title: 'Doctor connection',
                    subtitle:
                        'Doctor subscriptions appear here when the service is connected.',
                  ),
                  const SizedBox(height: 14),
                  const EmptyState(
                    icon: Icons.medical_services_outlined,
                    title: 'No doctor connected',
                    message: 'Doctor information is not available yet.',
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: null,
                    child: const Text('Browse doctors'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FormCard(
            title: 'Daily readings',
            subtitle: 'Enter any readings you want to keep track of.',
            child: Column(
              children: [
                const AppTextField(
                  label: 'Blood pressure',
                  hint: 'e.g. 120/80 mmHg',
                ),
                const SizedBox(height: 14),
                const AppTextField(
                  label: 'Blood sugar',
                  hint: 'e.g. 90 mg/dL',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 14),
                const AppTextField(
                  label: 'Heart rate',
                  hint: 'e.g. 72 bpm',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                const PrimaryButton(label: 'Save readings', onPressed: null),
                const SizedBox(height: 8),
                const Text(
                  'Saving will be enabled when data services are connected.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
