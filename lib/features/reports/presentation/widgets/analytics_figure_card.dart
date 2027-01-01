import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_analytics.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/report_value_format.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/growth_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';

/// A figure of the analytics: its icon, name, value, how it moved against the period before (a
/// badge "+25 %", green when the move is good, red when it is bad) and the value before. A tap
/// opens the report behind it.
class AnalyticsFigureCard extends StatelessWidget {
  const AnalyticsFigureCard({super.key, required this.card, this.onTap});

  final AnalyticsCard card;
  final VoidCallback? onTap;

  static (IconData, AppTone) _iconFor(String key) {
    final lower = key.toLowerCase();
    if (lower.contains('income') ||
        lower.contains('revenue') ||
        lower.contains('paid') ||
        lower.contains('topup')) {
      return (LucideIcons.arrowDownLeft, AppTone.success);
    }
    if (lower.contains('expense') ||
        lower.contains('debt') ||
        lower.contains('overdue') ||
        lower.contains('churn') ||
        lower.contains('left')) {
      return (LucideIcons.arrowUpRight, AppTone.error);
    }
    if (lower.contains('profit') ||
        lower.contains('net') ||
        lower.contains('cash') ||
        lower.contains('balance')) {
      return (LucideIcons.wallet, AppTone.info);
    }
    if (lower.contains('student') ||
        lower.contains('lead') ||
        lower.contains('candidate')) {
      return (LucideIcons.users, AppTone.info);
    }
    if (lower.contains('attendance') || lower.contains('lesson')) {
      return (LucideIcons.calendarCheck, AppTone.success);
    }
    return (LucideIcons.chartColumn, AppTone.neutral);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final figure = card.figure;
    final delta = card.deltaPercent;
    final (icon, iconTone) = _iconFor(figure.key);
    final soft = context.appColors.soft(iconTone);

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIconSquare(
                icon: icon,
                background: soft.background,
                foreground: soft.foreground,
                size: AppIconSquareSize.small,
              ),
              const SizedBox(width: AppSpacing.s2),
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
          const SizedBox(height: AppSpacing.s1h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatReportValue(l10n, figure.type, figure.value),
              maxLines: 1,
              style: theme.textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: AppSpacing.s1),
          Wrap(
            spacing: AppSpacing.s1h,
            runSpacing: AppSpacing.s1,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (delta != null) GrowthBadge(figure: figure.key, delta: delta),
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
