import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_button_face.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_menu_item.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_option.dart';

/// Compact language switch for a corner of the screen: a small pill with the flag, the short code
/// and an arrow. A tap opens a menu with every language (flag + its own name); the current one
/// sits on a soft blue plate with a check mark.
///
/// Saved on the device and applied at once, like `LanguageSheet` (the choice in the
/// profile). Both read [LanguageOption.all].
class LanguageMenuButton extends ConsumerWidget {
  const LanguageMenuButton({super.key});

  /// Width of the open menu: three 56 dp steps, the unit the framework rounds a menu's width to.
  static const double menuWidth = 168;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final current = LanguageOption.byCode(
      ref.watch(localeProvider).languageCode,
    );

    // The pill is a `Material` so the tap ripple is clipped to its rounded shape.
    return Material(
      color: scheme.surfaceContainer,
      shape: StadiumBorder(
        side: BorderSide(color: context.appColors.inputBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: PopupMenuButton<String>(
        tooltip: context.l10n.language,
        position: PopupMenuPosition.under,
        offset: const Offset(0, AppSpacing.s1),
        color: scheme.surfaceContainer,
        // Flat: a border instead of a shadow, like the cards (DESIGN.md).
        elevation: 0,
        constraints: const BoxConstraints.tightFor(width: menuWidth),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdBorder,
          side: BorderSide(color: scheme.outlineVariant),
        ),
        onSelected: (code) {
          ref.read(localeProvider.notifier).setLocale(Locale(code));
        },
        itemBuilder: (context) => [
          for (final option in LanguageOption.all)
            PopupMenuItem<String>(
              value: option.code,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
              child: LanguageMenuItem(
                option: option,
                selected: option.code == current.code,
              ),
            ),
        ],
        child: LanguageButtonFace(option: current),
      ),
    );
  }
}
