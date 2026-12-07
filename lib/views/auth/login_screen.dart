import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../core/constants/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/domain/app_user.dart';
import '../../features/patient/data/patient_repository.dart';
import '../shared/widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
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
        const SnackBar(content: Text('Enter your email and password.')),
      );
      return;
    }

    final auth = context.read<AuthController>();
    final success = await auth.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (success) {
      final user = auth.user!;
      if (user.role == AppRole.responder) {
        context.go(
          user.isApprovedResponder
              ? RouteNames.responderHome
              : RouteNames.responderPending,
        );
        return;
      }

      try {
        final hasProfile =
            await context.read<PatientRepository>().hasMedicalProfile(user.uid);
        if (!mounted) return;
        context.go(
          hasProfile ? RouteNames.qrHome : RouteNames.medicalDetails,
        );
      } on FirebaseException catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.message ?? 'Could not load your medical profile.',
            ),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Sign in failed.')),
      );
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your email first.')),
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
      child: Column(
        children: [
          const BrandHeader(),
          const SizedBox(height: 26),
          FormCard(
            title: 'Welcome back',
            subtitle: 'Sign in to access your emergency profile.',
            child: Column(
              children: [
                AppTextField(
                  label: 'Email',
                  hint: 'Enter your email',
                  keyboardType: TextInputType.emailAddress,
                  prefix: Icons.mail_outline,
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
                PrimaryButton(
                  label: isLoading ? 'Signing in...' : 'Sign in',
                  onPressed: isLoading ? null : _signIn,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => context.go(RouteNames.signup),
            child: const Text.rich(
              TextSpan(
                style: TextStyle(color: AppColors.mutedText),
                children: [
                  TextSpan(text: "Don't have an account? "),
                  TextSpan(
                    text: 'Create account',
                    style: TextStyle(
                      color: AppColors.primaryRed,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => context.go(RouteNames.responderLogin),
            icon: const Icon(Icons.shield_outlined),
            label: const Text('Authorized responder'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.text,
              backgroundColor: Colors.white,
              side: BorderSide.none,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}
