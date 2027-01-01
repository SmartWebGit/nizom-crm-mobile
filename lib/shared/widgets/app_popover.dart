import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/anchored_popup_route.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_popover_plate.dart';

/// Short details without leaving the screen (DESIGN.md, "AppPopover"): a white plate (radius 14,
/// 1 px border, soft shadow) with a little tail pointing at the widget of [anchorContext]. It sits
/// above the anchor, or below when there is no room. It pops in from 0.93 with a delicate
/// micro-overshoot from the anchor contact edge. A tap outside closes it.
///
/// [builder] gets the popover's own context: close it with `Navigator.pop(context)`.
Future<T?> showAppPopover<T>(
  BuildContext anchorContext, {
  required WidgetBuilder builder,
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
        builder: (context) => AppPopoverPlate(child: builder(context)),
        inset: AppSpacing.s2h,
      ),
    ),
  );
}

/// One "label — value" line of a popover ("Посещаемость — 96%").
class AppPopoverRow extends StatelessWidget {
  const AppPopoverRow({
    super.key,
    required this.label,
    required this.value,
    this.divider = true,
  });

  final String label;
  final String value;

  /// A thin line above the row (all rows but the first).
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.buttonSmall + 2),
      decoration: BoxDecoration(
        border: divider
            ? Border(top: BorderSide(color: scheme.outlineVariant))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
