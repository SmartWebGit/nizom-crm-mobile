import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_flag.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_option.dart';

/// What the closed button shows: the flag and the short code of the current language, an arrow.
class LanguageButtonFace extends StatelessWidget {
  const LanguageButtonFace({super.key, required this.option});

  final LanguageOption option;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SizedBox(
      // As tall as the back tile next to it on the forgot-password screen.
      height: AppSizes.iconButtonMedium,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: AppSpacing.s3,
          end: AppSpacing.s2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            LanguageFlag(asset: option.flagAsset),
            const SizedBox(width: AppSpacing.s2),
            Text(
              option.shortName,
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(width: AppSpacing.s1),
            Icon(
              LucideIcons.chevronDown,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
