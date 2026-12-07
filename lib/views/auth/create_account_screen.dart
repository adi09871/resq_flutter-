import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/route_names.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../shared/widgets.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    if (_nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complete all account fields.')),
      );
      return;
    }

    final auth = context.read<AuthController>();
    final success = await auth.createAccount(
      fullName: _nameController.text,
      phoneNumber: _phoneController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (success) {
      context.go(RouteNames.medicalDetails);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(auth.errorMessage ?? 'Account creation failed.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthController>().isLoading;
    return PatientScaffold(
      title: 'Create account',
      child: FormCard(
        title: 'Join ResQ',
        subtitle: 'Set up an account for your emergency profile.',
        child: Column(
          children: [
            AppTextField(
              label: 'Full name',
              hint: 'Your full name',
              controller: _nameController,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Phone number',
              hint: 'Your phone number',
              keyboardType: TextInputType.phone,
              controller: _phoneController,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Email',
              hint: 'Enter your email',
              keyboardType: TextInputType.emailAddress,
              controller: _emailController,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Password',
              hint: 'Create a password',
              obscureText: true,
              controller: _passwordController,
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: isLoading ? 'Creating account...' : 'Create account',
              onPressed: isLoading ? null : _createAccount,
            ),
          ],
        ),
      ),
    );
  }
}
