import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_analytics.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/report_value_format.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// A figure of the analytics: its name, the value, how it moved against the period before (a
/// badge "+25 %", green when the move is good) and the value before. A tap opens the report behind
/// it.
class AnalyticsFigureCard extends StatelessWidget {
  const AnalyticsFigureCard({super.key, required this.card, this.onTap});

  final AnalyticsCard card;
  final VoidCallback? onTap;

  /// Figures that are better when they go down.
  static const _lowerIsBetter = {'expense', 'balance', 'debtorsCount', 'left'};

  AppTone _tone(num delta) {
    if (delta == 0) return AppTone.neutral;
    final good = _lowerIsBetter.contains(card.figure.key)
        ? delta < 0
        : delta > 0;
    return good ? AppTone.success : AppTone.error;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final figure = card.figure;
    final delta = card.deltaPercent;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  figure.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ),
              if (onTap != null)
                Icon(LucideIcons.chevronRight, size: 16, color: muted),
            ],
          ),
          const SizedBox(height: AppSpacing.s1),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatReportValue(l10n, figure.type, figure.value),
              style: theme.textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: AppSpacing.s1),
          Wrap(
            spacing: AppSpacing.s1h,
            runSpacing: AppSpacing.s1,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (delta != null)
                StatusBadge(
                  label: '${delta > 0 ? '+' : ''}${formatScore(delta)} %',
                  tone: _tone(delta),
                  icon: delta >= 0
                      ? LucideIcons.trendingUp
                      : LucideIcons.trendingDown,
                ),
              Text(
                l10n.reportsWasBefore(
                  formatReportValue(l10n, figure.type, card.previousValue),
                ),
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
