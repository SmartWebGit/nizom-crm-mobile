import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/gender_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';

/// Tinted gender pill (`Female` pink, `Male` blue) with an icon + localized text.
/// Renders muted "Not specified" text when [gender] is `null`.
class GenderBadge extends StatelessWidget {
  const GenderBadge({super.key, required this.gender});

  final Gender? gender;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final value = gender;
    if (value == null) {
      return Text(
        l10n.notSpecified,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    final colors = context.appColors;
    final (Color base, Color text, IconData icon) = switch (value) {
      Gender.female => (colors.female, colors.femaleText, LucideIcons.venus),
      Gender.male => (
        theme.colorScheme.primary,
        colors.primaryText,
        LucideIcons.mars,
      ),
    };

    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: ShapeDecoration(
        color: colors.tinted(base),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: text),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              value.label(l10n),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
