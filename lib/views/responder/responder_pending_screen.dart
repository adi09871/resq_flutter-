import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../features/auth/domain/app_user.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../shared/widgets.dart';

class ResponderPendingScreen extends StatelessWidget {
  const ResponderPendingScreen({super.key});

  Future<void> _refreshApproval(BuildContext context) async {
    final auth = context.read<AuthController>();
    final success = await auth.refreshCurrentUser();
    if (!context.mounted) return;

    if (success && auth.user?.isApprovedResponder == true) {
      context.go(RouteNames.responderHome);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Your application is still awaiting approval.'
              : auth.errorMessage ?? 'Could not refresh approval status.',
        ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    try {
      await context.read<AuthController>().signOut();
      if (context.mounted) context.go(RouteNames.roleSelection);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sign out failed: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final user = auth.user;
    final status = user?.responderStatus;
    final isRejected = status == ResponderStatus.rejected;

    return ResponderScaffold(
      title: 'Responder application',
      child: FormCard(
        title: isRejected ? 'Application not approved' : 'Approval pending',
        subtitle: isRejected
            ? 'Contact your organization administrator to review your application.'
            : 'Patient records and scanning unlock after an administrator verifies your credentials.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (user?.responderId != null) ...[
              const SectionLabel('Your responder ID'),
              const SizedBox(height: 6),
              SelectableText(
                user!.responderId!,
                style: const TextStyle(
                  color: AppColors.responderGreen,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              user?.email ?? 'Sign in to view your application status.',
              style: const TextStyle(color: AppColors.mutedText),
            ),
            const SizedBox(height: 20),
            if (!isRejected)
              PrimaryButton(
                label: auth.isLoading ? 'Checking...' : 'Check approval status',
                color: AppColors.responderGreen,
                onPressed:
                    auth.isLoading ? null : () => _refreshApproval(context),
              ),
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: () => _signOut(context),
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.responderGreen,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
