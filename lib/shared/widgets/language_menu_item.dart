import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_flag.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_menu_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_option.dart';

/// One row of the open menu. The current language gets a `primarySoft` plate, bold text in
/// `primaryText` and a check mark: color is never the only sign.
class LanguageMenuItem extends StatelessWidget {
  const LanguageMenuItem({
    super.key,
    required this.option,
    required this.selected,
  });

  final LanguageOption option;
  final bool selected;

  static const double _height = 44;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final color = selected ? colors.primaryText : theme.colorScheme.onSurface;

    return Semantics(
      selected: selected,
      child: SizedBox(
        // The menu is `LanguageMenuButton.menuWidth` wide and each item has `AppSpacing.s2` of padding on both sides.
        width: LanguageMenuButton.menuWidth - 2 * AppSpacing.s2,
        height: _height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? colors.primarySoft : null,
            borderRadius: AppRadius.smBorder,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
            child: Row(
              children: [
                LanguageFlag(asset: option.flagAsset),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Text(
                    option.nativeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: color,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (selected) Icon(LucideIcons.check, size: 20, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
