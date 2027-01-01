import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// Meaning of a badge. Same values as [AppTone]; the name stays for the enum extensions that
/// already return it.
typedef StatusTone = AppTone;

/// Small status label (24 high, radius 8): a soft plate of the tone and the tone's text color,
/// 12/700 (DESIGN.md, "Мягкие подложки бейджей"). There is no solid variant: solid color belongs
/// to buttons and journal keys, which have an edge.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.icon,
    this.dot = false,
    this.solid = false,
  });

  final String label;
  final StatusTone tone;

  /// Optional 14 dp icon before the label (a check for "paid", a clock for "soon").
  final IconData? icon;

  /// A small dot of the tone color before the label ("● Идёт").
  final bool dot;

  /// The one solid badge of the kit: "Сейчас" on the selected (current) row, blue with white text.
  /// Only the info tone has a solid look; other tones stay soft.
  final bool solid;

  static const double height = 24;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final soft = solid && tone == AppTone.info
        ? ToneColors(colors.primaryFill, colors.onSuccess)
        : colors.soft(tone);
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: soft.foreground, fontWeight: FontWeight.w700);

    // A status that changes in place (paid, lesson started) blends into its new tone.
    return AnimatedContainer(
      duration: AppMotion.resolve(context, AppMotion.micro),
      curve: AppMotion.standard,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
      decoration: BoxDecoration(
        color: soft.background,
        borderRadius: AppRadius.smBorder,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: AppSpacing.s1h,
              height: AppSpacing.s1h,
              decoration: BoxDecoration(
                color: soft.foreground,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.s1h),
          ] else if (icon != null) ...[
            Icon(icon, size: 14, color: soft.foreground),
            const SizedBox(width: AppSpacing.s1),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}
