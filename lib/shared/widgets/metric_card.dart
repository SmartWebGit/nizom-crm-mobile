import 'package:material_ui/material_ui.dart';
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
    this.onTap,
  });

  final String label;
  final String value;
  final IconData? icon;

  /// Makes the whole tile tappable (for example, opens the matching list).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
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
                // Long sums shrink instead of wrapping or getting cut.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: AppRollingText(
                    value,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: AppSpacing.s2),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s2),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: AppRadius.mdBorder,
                  ),
                  child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
