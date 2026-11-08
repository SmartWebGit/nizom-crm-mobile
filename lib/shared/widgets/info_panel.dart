import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

import 'app_card.dart';

/// Small card with a caption on top and free content below (a "stat tile" of the detail screens).
class InfoPanel extends StatelessWidget {
  const InfoPanel({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          child,
        ],
      ),
    );
  }
}
