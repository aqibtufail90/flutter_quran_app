import 'package:flutter/material.dart';
import 'package:quran_app/core/theme/app_theme.dart';

/// A horizontal divider with a label centered on top of it, e.g.
/// "or continue with".
class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        const Expanded(child: Divider(color: AppColors.border)),
      ],
    );
  }
}