import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_rolling_text.dart';

/// KPI tile: a caption, a big number and an optional icon (the web's `StatCard`).
///
/// [value] is already formatted by the caller (`formatTjs`, a plain count, a percent).
/// Put several in a [KpiRow] for a horizontal strip.
class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.iconTone,
    this.note,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData? icon;

  /// Soft tone for the icon badge; `null` keeps the primary container look.
  final AppTone? iconTone;

  /// What the number is made of, in a quiet line under it (`Доставлено: 40`).
  final String? note;

  /// Makes the whole tile tappable (for example, opens the matching list).
  final VoidCallback? onTap;

  /// The size [value] takes in one line in [style].
  Size _figureSize(BuildContext context, TextStyle? style) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final size = painter.size;
    painter.dispose();
    return size;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final figure = theme.textTheme.headlineSmall;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          Row(
            children: [
              Expanded(
                // Long sums shrink instead of wrapping or getting cut. The scale follows the new
                // figure only: a box of its measured size gives the size, the rolling figure is
                // laid over it. Sized by the rolling text itself, the old and the new figure side
                // by side would change the scale for the length of the roll and the digits would
                // "breathe".
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      SizedBox.fromSize(size: _figureSize(context, figure)),
                      Positioned(
                        left: 0,
                        top: 0,
                        child: AppRollingText(value, style: figure),
                      ),
                    ],
                  ),
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: AppSpacing.s2),
                Builder(
                  builder: (context) {
                    final tone = iconTone == null
                        ? null
                        : context.appColors.soft(iconTone!);
                    return Container(
                      padding: const EdgeInsets.all(AppSpacing.s2),
                      decoration: BoxDecoration(
                        color: tone?.background ?? scheme.primaryContainer,
                        borderRadius: AppRadius.mdBorder,
                      ),
                      child: Icon(
                        icon,
                        size: 20,
                        color: tone?.foreground ?? scheme.onPrimaryContainer,
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
          if (note case final note?) ...[
            const SizedBox(height: AppSpacing.s1),
            Text(
              note,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
