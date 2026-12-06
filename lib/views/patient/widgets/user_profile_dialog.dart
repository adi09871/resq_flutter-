import 'package:flutter/material.dart';

import '../../../core/constants/route_names.dart';
import '../../../core/theme/app_colors.dart';
import 'package:go_router/go_router.dart';

Future<void> showUserProfileDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Your profile'),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProfileItem(label: 'Name', value: 'Not connected'),
          _ProfileItem(label: 'Email', value: 'Not connected'),
          _ProfileItem(label: 'Phone', value: 'Not connected'),
          _ProfileItem(label: 'Blood group', value: 'Not set'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            context.go(RouteNames.login);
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
