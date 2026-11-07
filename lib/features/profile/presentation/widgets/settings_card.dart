import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_selector.dart';
import 'package:nizom_crm_mobile/shared/widgets/theme_mode_selector.dart';

class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final titleStyle = Theme.of(context).textTheme.titleMedium;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.settings, style: titleStyle),
          const SizedBox(height: AppSpacing.s4),
          Text(l10n.language, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.s2),
          const SizedBox(width: double.infinity, child: LanguageSelector()),
          const SizedBox(height: AppSpacing.s4),
          Text(l10n.theme, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.s2),
          const SizedBox(width: double.infinity, child: ThemeModeSelector()),
        ],
      ),
    );
  }
}
