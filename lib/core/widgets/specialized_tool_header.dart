import 'package:flutter/material.dart';

import '../constants/k_spacing.dart';
import '../theme/k_theme_extension.dart';

class SpecializedToolHeader extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final String? categoryText;

  const SpecializedToolHeader({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    this.categoryText,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: KSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 24, color: palette.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  (categoryText?.trim().isNotEmpty ?? false)
                      ? categoryText!.toUpperCase()
                      : 'MATHEMATICAL WORKSPACE',
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: palette.primary, letterSpacing: 1.2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.8),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(
              description,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: palette.textSecondary, height: 1.6),
            ),
          ),
        ],
      ),
    );
  }
}
