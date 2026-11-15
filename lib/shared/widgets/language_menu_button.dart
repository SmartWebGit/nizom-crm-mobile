import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_flag.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_option.dart';

/// Compact language switch for a corner of the screen: a small pill with the flag, the short code
/// and an arrow. A tap opens a menu with every language (flag + its own name); the current one
/// sits on a soft blue plate with a check mark.
///
/// Saved on the device and applied at once, like `LanguageSelector` (the full-width switch in the
/// profile). Both read [LanguageOption.all].
class LanguageMenuButton extends ConsumerWidget {
  const LanguageMenuButton({super.key});

  /// Width of the open menu: three 56 dp steps, the unit the framework rounds a menu's width to.
  static const double _menuWidth = 168;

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
        constraints: const BoxConstraints.tightFor(width: _menuWidth),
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
              child: _LanguageMenuItem(
                option: option,
                selected: option.code == current.code,
              ),
            ),
        ],
        child: _LanguageButtonFace(option: current),
      ),
    );
  }
}

/// What the closed button shows: the flag and the short code of the current language, an arrow.
class _LanguageButtonFace extends StatelessWidget {
  const _LanguageButtonFace({required this.option});

  final LanguageOption option;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SizedBox(
      height: AppSizes.buttonSmall,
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
              Icons.keyboard_arrow_down_rounded,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// One row of the open menu. The current language gets a `primarySoft` plate, bold text in
/// `primaryText` and a check mark: color is never the only sign.
class _LanguageMenuItem extends StatelessWidget {
  const _LanguageMenuItem({required this.option, required this.selected});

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
        // The menu is `_menuWidth` wide and each item has `AppSpacing.s2` of padding on both sides.
        width: LanguageMenuButton._menuWidth - 2 * AppSpacing.s2,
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
                if (selected) Icon(Icons.check_rounded, size: 20, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
