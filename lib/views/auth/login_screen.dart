import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../shared/widgets.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                const AppTextField(
                  label: 'Email',
                  hint: 'Enter your email',
                  keyboardType: TextInputType.emailAddress,
                  prefix: Icons.mail_outline,
                ),
                const SizedBox(height: 15),
                const AppTextField(
                  label: 'Password',
                  hint: 'Enter your password',
                  obscureText: true,
                  prefix: Icons.lock_outline,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    child: const Text('Forgot password?'),
                  ),
                ),
                PrimaryButton(
                  label: 'Sign in',
                  onPressed: () => context.go(RouteNames.medicalDetails),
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
