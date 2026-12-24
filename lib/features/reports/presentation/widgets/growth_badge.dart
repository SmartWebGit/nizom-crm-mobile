import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/reports/domain/analytics_group.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// How a figure of the analytics moved against the period before: `+25 %`, green when the move is
/// good for the branch, red when it is bad, grey when it is neither.
class GrowthBadge extends StatelessWidget {
  const GrowthBadge({
    super.key,
    required this.figure,
    required this.delta,
    this.name,
  });

  /// The key of the figure (`cashIncome`, `expense`): it says which way is good.
  final String figure;
  final num delta;

  /// Stands before the percent where nothing else names the figure.
  final String? name;

  @override
  Widget build(BuildContext context) {
    final change = '${delta > 0 ? '+' : ''}${formatPercent(delta)}';
    return StatusBadge(
      label: name == null ? change : '$name $change',
      tone: switch (AnalyticsGroup.of(figure).growthOf(figure).isGood(delta)) {
        true => AppTone.success,
        false => AppTone.error,
        null => AppTone.neutral,
      },
      icon: delta >= 0 ? LucideIcons.trendingUp : LucideIcons.trendingDown,
    );
  }
}
