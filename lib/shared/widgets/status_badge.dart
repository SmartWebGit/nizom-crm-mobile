import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';

enum StatusTone { success, warning, error, info, neutral }

/// Small status pill (24 high): the status color at 10% (light) or 15% (dark) as background and
/// the matching *text* color for the label, so contrast stays AA in both themes (DESIGN.md).
/// There is no filled variant: white on the warning color is only about 3.2:1.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.icon,
  });

  final String label;
  final StatusTone tone;

  /// Optional 14 dp icon before the label (a check for "paid", a clock for "soon").
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final (Color base, Color text) = switch (tone) {
      StatusTone.success => (colors.success, colors.successText),
      StatusTone.warning => (colors.warning, colors.warningText),
      StatusTone.error => (
        Theme.of(context).colorScheme.error,
        colors.errorText,
      ),
      StatusTone.info => (
        Theme.of(context).colorScheme.primary,
        colors.primaryText,
      ),
      StatusTone.neutral => (colors.neutral, colors.neutralText),
    };

    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: ShapeDecoration(
        color: colors.tinted(base),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: text),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            maxLines: 1,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: text, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
