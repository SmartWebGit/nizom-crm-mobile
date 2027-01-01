import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// Red counter on an icon or a tab (unread notifications, unmarked lessons): a 20 high pill with a
/// white 11/700 number and, over an icon, a 1.5 px ring of the card color so it stands off the tile.
/// More than 99 shows "99+". Zero draws nothing. Pops in smoothly with a gentle micro-overshoot.
class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count, this.ring = true});

  final int count;

  /// The ring of the card color (on an icon). Inside a tab label there is no ring.
  final bool ring;

  static const double size = 20;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final text = count > 99 ? '99+' : '$count';
    final reduced = AppMotion.reduced(context);

    final badge = count <= 0
        ? const SizedBox.shrink(key: ValueKey('empty'))
        : Container(
            key: ValueKey<String>(text),
            constraints: const BoxConstraints(minWidth: size),
            height: size,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: colors.errorFill,
              borderRadius: BorderRadius.circular(size / 2),
              border: ring
                  ? Border.all(color: colors.card, width: AppSizes.border)
                  : null,
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                text,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: colors.onSuccess, letterSpacing: 0),
              ),
            ),
          );

    final currentKey = badge.key;
    return AnimatedSwitcher(
      duration: reduced ? Duration.zero : AppMotion.fast,
      reverseDuration: reduced ? Duration.zero : AppMotion.micro,
      switchInCurve: AppMotion.popCurve,
      switchOutCurve: AppMotion.exitReverse,
      transitionBuilder: (child, animation) {
        final isCurrent = child.key == currentKey;
        return ExcludeSemantics(
          excluding: !isCurrent,
          child: IgnorePointer(
            ignoring: !isCurrent,
            child: FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.82, end: 1).animate(animation),
                child: child,
              ),
            ),
          ),
        );
      },
      child: badge,
    );
  }
}
