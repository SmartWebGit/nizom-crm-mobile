import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_button_face.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_menu_item.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_option.dart';

/// Compact language switch for a corner of the screen: a white key with an edge (like the outline
/// icon buttons) showing the flag, the short code and an arrow. A tap opens a menu with every
/// language (flag + its own name); the current one sits on a soft blue plate with a check mark.
///
/// Saved on the device and applied at once, like `LanguageSheet` (the choice in the
/// profile). Both read [LanguageOption.all].
class LanguageMenuButton extends ConsumerStatefulWidget {
  const LanguageMenuButton({super.key});

  /// Width of the open menu: three 56 dp steps, the unit the framework rounds a menu's width to.
  static const double menuWidth = 168;

  @override
  ConsumerState<LanguageMenuButton> createState() => _LanguageMenuButtonState();
}

class _LanguageMenuButtonState extends ConsumerState<LanguageMenuButton> {
  /// The key itself is the [EdgePressable] (press and tick); the menu button only places and shows
  /// the menu under it.
  final _menuKey = GlobalKey<PopupMenuButtonState<String>>();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final current = LanguageOption.byCode(
      ref.watch(localeProvider).languageCode,
    );

    return PopupMenuButton<String>(
      key: _menuKey,
      tooltip: context.l10n.language,
      position: PopupMenuPosition.under,
      offset: const Offset(0, AppSpacing.s1),
      color: scheme.surfaceContainer,
      // Flat: a border instead of a shadow, like the cards (DESIGN.md).
      elevation: 0,
      constraints: const BoxConstraints.tightFor(
        width: LanguageMenuButton.menuWidth,
      ),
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
      // The face is 40 + a 2 px edge: the box keeps the 44 tap area.
      child: SizedBox(
        height: AppSizes.minTouch,
        child: Center(
          // As wide as the key, not as the screen.
          widthFactor: 1,
          child: EdgePressable(
            onTap: () => _menuKey.currentState?.showButtonMenu(),
            face: colors.card,
            edge: colors.border,
            border: colors.border,
            semanticLabel: context.l10n.language,
            child: LanguageButtonFace(option: current),
          ),
        ),
      ),
    );
  }
}
