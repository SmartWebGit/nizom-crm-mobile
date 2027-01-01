import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';

/// Opens [builder] as the app's bottom sheet, the same way everywhere (DESIGN.md, "showAppSheet"):
/// - from the root navigator, so the bottom bar never covers the sheet;
/// - with the 40 x 5 drag handle on top; it follows the finger down;
/// - slides up in 300 ms with [AppMotion.enter] and dismisses in 230 ms with [AppMotion.exitReverse];
/// - as tall as its content, up to almost the whole screen (long forms scroll inside).
///
/// The look (card color, radius 24, dimmed background) comes from `bottomSheetTheme`. Start the
/// content with [AppSheetHeader] for the title and the close button.
///
/// [guarded] is for a form that may hold typed data (with `UnsavedSheetGuard` inside): there is no
/// handle and no drag down, because a drag closes a sheet without asking.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool guarded = false,
}) {
  final reduced = AppMotion.reduced(context);
  AppHaptics.press();
  return AppSounds.around(
    showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      showDragHandle: !guarded,
      enableDrag: !guarded,
      // Without the handle's height a tall form would slide its "×" under the status bar.
      useSafeArea: guarded,
      isScrollControlled: true,
      sheetAnimationStyle: reduced
          ? AnimationStyle.noAnimation
          : const AnimationStyle(
              duration: AppMotion.sheetEnter,
              reverseDuration: AppMotion.sheetExit,
              curve: AppMotion.enter,
              reverseCurve: AppMotion.exitReverse,
            ),
      builder: guarded
          ? (context) => Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s4),
              child: builder(context),
            )
          : builder,
    ),
  );
}

/// Title (18/800), an optional muted subtitle and the grey "×" button of a sheet.
class AppSheetHeader extends StatelessWidget {
  const AppSheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showClose = true,
  });

  final String title;
  final String? subtitle;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: textTheme.titleMedium),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: AppSpacing.s1 / 2),
                Text(
                  subtitle!,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (showClose)
          AppIconButton(
            icon: LucideIcons.x,
            tooltip: context.l10n.actionClose,
            variant: AppIconButtonVariant.secondary,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
      ],
    );
  }
}
