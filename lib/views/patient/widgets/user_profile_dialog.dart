import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../features/auth/presentation/auth_controller.dart';
import '../../../features/patient/data/patient_repository.dart';

Future<void> showUserProfileDialog(BuildContext context) {
  final appContext = context;
  final user = context.read<AuthController>().user;
  final profileFuture = user == null
      ? null
      : context.read<PatientRepository>().findByPatientId(user.uid);

  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Your profile'),
      content: FutureBuilder(
        future: profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(
              height: 72,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return Text(
              'Could not load profile: ${snapshot.error}',
              style: const TextStyle(color: AppColors.mutedText),
            );
          }
          final profile = snapshot.data;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProfileItem(
                label: 'Name',
                value: user?.displayName ?? 'Not set',
              ),
              _ProfileItem(label: 'Email', value: user?.email ?? 'Not set'),
              _ProfileItem(
                label: 'Phone',
                value: user?.phoneNumber ?? 'Not set',
              ),
              _ProfileItem(
                label: 'Blood group',
                value: profile?.bloodGroup.isNotEmpty == true
                    ? profile!.bloodGroup
                    : 'Not set',
              ),
            ],
          );
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Close'),
        ),
        TextButton(
          onPressed: () async {
            Navigator.pop(dialogContext);
            try {
              await appContext.read<AuthController>().signOut();
            } catch (error) {
              if (!appContext.mounted) return;
              ScaffoldMessenger.of(appContext).showSnackBar(
                SnackBar(content: Text('Sign out failed: $error')),
              );
              return;
            }
            if (appContext.mounted) {
              appContext.go(RouteNames.roleSelection);
            }
          },
          child: const Text(
            'Sign out',
            style: TextStyle(color: AppColors.primaryRed),
          ),
        ),
      ],
    ),
  );
}

class _ProfileItem extends StatelessWidget {
  const _ProfileItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Text(value, style: const TextStyle(color: AppColors.mutedText)),
        ],
      ),
    );
  }
}
