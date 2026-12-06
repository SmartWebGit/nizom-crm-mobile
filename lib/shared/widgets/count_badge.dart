import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// Red counter on an icon or a tab (unread notifications, unmarked lessons): a 20 high pill with a
/// white 11/700 number and, over an icon, a 1.5 px ring of the card color so it stands off the tile.
/// More than 99 shows "99+". Zero draws nothing.
class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count, this.ring = true});

  final int count;

  /// The ring of the card color (on an icon). Inside a tab label there is no ring.
  final bool ring;

  static const double size = 20;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final colors = context.appColors;
    final text = count > 99 ? '99+' : '$count';
    return Container(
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
  }
}
