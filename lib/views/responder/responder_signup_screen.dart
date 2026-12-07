import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../shared/widgets.dart';

class ResponderSignupScreen extends StatefulWidget {
  const ResponderSignupScreen({super.key});

  @override
  State<ResponderSignupScreen> createState() => _ResponderSignupScreenState();
}

class _ResponderSignupScreenState extends State<ResponderSignupScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _licenseController = TextEditingController();
  final _facilityController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _licenseController.dispose();
    _facilityController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitApplication() async {
    if (_nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _licenseController.text.trim().isEmpty ||
        _facilityController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Complete all responder application fields.')),
      );
      return;
    }

    final auth = context.read<AuthController>();
    final success = await auth.createResponderAccount(
      fullName: _nameController.text,
      phoneNumber: _phoneController.text,
      email: _emailController.text,
      password: _passwordController.text,
      licenseNumber: _licenseController.text,
      facilityName: _facilityController.text,
    );
    if (!mounted) return;
    if (success) {
      context.go(RouteNames.responderPending);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Application could not be sent.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthController>().isLoading;
    return AuthLayout(
      responder: true,
      child: Column(
        children: [
          const BrandHeader(responder: true),
          const SizedBox(height: 22),
          FormCard(
            title: 'Responder application',
            subtitle:
                'Create your account. Patient access starts after credential approval.',
            child: Column(
              children: [
                AppTextField(
                  label: 'Full name',
                  hint: 'Your name',
                  controller: _nameController,
                ),
                const SizedBox(height: 13),
                AppTextField(
                  label: 'Work email',
                  hint: 'name@organization.com',
                  keyboardType: TextInputType.emailAddress,
                  controller: _emailController,
                ),
                const SizedBox(height: 13),
                AppTextField(
                  label: 'Phone number',
                  hint: 'Your contact number',
                  keyboardType: TextInputType.phone,
                  controller: _phoneController,
                ),
                const SizedBox(height: 13),
                AppTextField(
                  label: 'License / employee ID',
                  hint: 'Credential used for verification',
                  controller: _licenseController,
                ),
                const SizedBox(height: 13),
                AppTextField(
                  label: 'Hospital / organization',
                  hint: 'Your workplace',
                  controller: _facilityController,
                ),
                const SizedBox(height: 13),
                AppTextField(
                  label: 'Password',
                  hint: 'At least 6 characters',
                  obscureText: true,
                  controller: _passwordController,
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: isLoading ? 'Submitting...' : 'Submit for approval',
                  color: AppColors.responderGreen,
                  onPressed: isLoading ? null : _submitApplication,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => context.go(RouteNames.responderLogin),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.responderGreen,
            ),
            child: const Text('Already registered? Sign in'),
          ),
        ],
      ),
    );
  }
}
