import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../features/auth/domain/app_user.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../shared/widgets.dart';

class ResponderLoginScreen extends StatefulWidget {
  const ResponderLoginScreen({super.key});

  @override
  State<ResponderLoginScreen> createState() => _ResponderLoginScreenState();
}

class _ResponderLoginScreenState extends State<ResponderLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your work email and password.')),
      );
      return;
    }

    final auth = context.read<AuthController>();
    final success = await auth.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Sign in failed.')),
      );
      return;
    }

    final user = auth.user!;
    if (user.role != AppRole.responder) {
      await auth.signOut();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This is a public user account. Use public sign-in.'),
        ),
      );
      return;
    }

    context.go(
      user.isApprovedResponder
          ? RouteNames.responderHome
          : RouteNames.responderPending,
    );
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your work email first.')),
      );
      return;
    }
    final auth = context.read<AuthController>();
    await auth.sendPasswordResetEmail(email);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          auth.errorMessage ?? 'Password reset email sent.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthController>().isLoading;
    return AuthLayout(
      responder: true,
      child: Column(
        children: [
          const BrandHeader(responder: true),
          const SizedBox(height: 26),
          FormCard(
            title: 'Responder access',
            subtitle: 'Authorized personnel only.',
            child: Column(
              children: [
                AppTextField(
                  label: 'Work email',
                  hint: 'Enter your registered email',
                  keyboardType: TextInputType.emailAddress,
                  prefix: Icons.badge_outlined,
                  controller: _emailController,
                ),
                const SizedBox(height: 15),
                AppTextField(
                  label: 'Password',
                  hint: 'Enter your password',
                  obscureText: true,
                  prefix: Icons.lock_outline,
                  controller: _passwordController,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: isLoading ? null : _resetPassword,
                    child: const Text('Forgot password?'),
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: isLoading ? 'Signing in...' : 'Access system',
                  color: AppColors.responderGreen,
                  onPressed: isLoading ? null : _signIn,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: () => context.go(RouteNames.responderSignup),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.responderGreen,
            ),
            child: const Text('New responder? Apply for access'),
          ),
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: () => context.go(RouteNames.login),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back to public sign in'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.responderGreen,
            ),
          ),
        ],
      ),
    );
  }
}
