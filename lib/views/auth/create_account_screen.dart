import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/route_names.dart';
import '../shared/widgets.dart';

class CreateAccountScreen extends StatelessWidget {
  const CreateAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PatientScaffold(
      title: 'Create account',
      child: FormCard(
        title: 'Join ResQ',
        subtitle: 'Set up an account for your emergency profile.',
        child: Column(
          children: [
            const AppTextField(label: 'Full name', hint: 'Your full name'),
            const SizedBox(height: 14),
            const AppTextField(
              label: 'Phone number',
              hint: 'Your phone number',
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 14),
            const AppTextField(
              label: 'Email',
              hint: 'Enter your email',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 14),
            const AppTextField(
              label: 'Password',
              hint: 'Create a password',
              obscureText: true,
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Create account',
              onPressed: () => context.go(RouteNames.medicalDetails),
            ),
          ],
        ),
      ),
    );
  }
}
