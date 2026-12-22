import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/anchored_popup_route.dart';

/// One action of [showAppMenu].
class AppMenuItem<T> {
  const AppMenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.danger = false,
  });

  final T value;
  final String label;
  final IconData? icon;

  /// Red, below a thin line ("Cancel the lesson").
  final bool danger;
}

/// Actions by a long press on a row (DESIGN.md, "showAppMenu"): a plate like the popover, items
/// 42 high, a dangerous item red under a line. Returns the chosen value or `null`.
Future<T?> showAppMenu<T>(
  BuildContext anchorContext, {
  required List<AppMenuItem<T>> items,
}) {
  final box = anchorContext.findRenderObject()! as RenderBox;
  final navigator = Navigator.of(anchorContext, rootNavigator: true);
  final overlayBox =
      navigator.overlay!.context.findRenderObject()! as RenderBox;
  final anchor = Rect.fromPoints(
    box.localToGlobal(Offset.zero, ancestor: overlayBox),
    box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlayBox),
  );
  AppHaptics.press();
  return AppSounds.around(
    navigator.push<T>(
      AnchoredPopupRoute<T>(
        anchor: anchor,
        reduced: AppMotion.reduced(anchorContext),
        barrierLabel: MaterialLocalizations.of(anchorContext)
            .modalBarrierDismissLabel,
        inset: 0,
        alignEnd: true,
        width: 240,
        builder: (context) => _MenuPlate<T>(items: items),
      ),
    ),
  );
}

class _MenuPlate<T> extends StatelessWidget {
  const _MenuPlate({required this.items});

  final List<AppMenuItem<T>> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: colors.card,
      elevation: 12,
      shadowColor: colors.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgBorder,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in items) ...[
              if (item.danger) Divider(color: scheme.outlineVariant, height: 1),
              InkWell(
                enableFeedback: false,
                borderRadius: AppRadius.avatarBorder,
                onTap: () {
                  AppHaptics.tick();
                  Navigator.of(context).pop(item.value);
                },
                child: SizedBox(
                  height: 42,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s2h,
                    ),
                    child: Row(
                      children: [
                        if (item.icon != null) ...[
                          Icon(
                            item.icon,
                            size: 20,
                            color: item.danger
                                ? colors.errorText
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: AppSpacing.s2h),
                        ],
                        Expanded(
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              color: item.danger
                                  ? colors.errorText
                                  : scheme.onSurface,
                              fontWeight: item.danger
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
