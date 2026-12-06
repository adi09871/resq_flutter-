import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../shared/widgets.dart';

class ResponderLoginScreen extends StatelessWidget {
  const ResponderLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                const AppTextField(
                  label: 'Responder ID',
                  hint: 'Enter your responder ID',
                  prefix: Icons.badge_outlined,
                ),
                const SizedBox(height: 15),
                const AppTextField(
                  label: 'Password',
                  hint: 'Enter your password',
                  obscureText: true,
                  prefix: Icons.lock_outline,
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Access system',
                  color: AppColors.responderGreen,
                  onPressed: () => context.go(RouteNames.responderHome),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: () => context.go(RouteNames.login),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back to patient sign in'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.responderGreen,
            ),
          ),
        ],
      ),
    );
  }
}
