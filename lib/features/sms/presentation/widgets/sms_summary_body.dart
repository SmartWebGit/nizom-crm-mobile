import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_counters.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_columns.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_labels.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_blocked_note.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_breakdown.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_chart.dart';
import 'package:nizom_crm_mobile/shared/widgets/kpi_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/metric_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/time_columns.dart';

/// The period's SMS in figures, day by day, by event and by source (the web's "Summary" tab).
class SmsSummaryBody extends StatelessWidget {
  const SmsSummaryBody({
    super.key,
    required this.summary,
    required this.periodTitle,
  });

  final SmsSummary summary;

  /// What the totals are for: "In the period", or "In the last 30 days".
  final String periodTitle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final totals = summary.totals;
    const gap = SizedBox(height: AppSpacing.s3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (summary.isBalanceOut) ...[
          SmsBlockedNote(count: totals.blocked),
          gap,
        ],
        KpiGrid(
          children: [
            MetricCard(
              label: l10n.smsSummaryTotal,
              value: '${totals.total}',
              icon: LucideIcons.messagesSquare,
              note: totals.queued > 0
                  ? '${l10n.smsStatusQueued}: ${totals.queued}'
                  : null,
            ),
            MetricCard(
              label: l10n.smsSummarySent,
              value: '${totals.sent}',
              icon: LucideIcons.checkCheck,
              note: [
                '${l10n.smsSummaryDelivered}: ${totals.delivered}',
                if (totals.undelivered > 0)
                  '${l10n.smsDeliveryUndelivered}: ${totals.undelivered}',
              ].join('\n'),
            ),
            MetricCard(
              label: l10n.smsSummaryFailed,
              value: '${totals.failed}',
              icon: LucideIcons.circleX,
            ),
            MetricCard(
              label: l10n.smsStatusBlocked,
              value: '${totals.blocked}',
              icon: LucideIcons.ban,
            ),
            MetricCard(
              label: l10n.smsStatusSkipped,
              value: '${totals.skipped}',
              icon: LucideIcons.circleSlash,
            ),
            MetricCard(
              label: l10n.smsSummaryCharged,
              value: '${totals.chargedParts}',
              icon: LucideIcons.coins,
            ),
          ],
        ),
        if (totals.total > 0) ...[
          gap,
          SectionDivider(
            label: isDrawnByMonth(summary.byDay.length)
                ? l10n.smsSummaryByMonth
                : l10n.smsSummaryByDay,
          ),
          gap,
          AppColumnsChart(
            series: smsColumnSeries(l10n),
            entries: smsColumns(l10n, summary.byDay),
            totalTitle: periodTitle,
          ),
        ],
        if (summary.byEvent.isNotEmpty) ...[
          gap,
          SectionDivider(label: l10n.smsSummaryByEvent),
          gap,
          SmsBreakdown(
            rows: [
              for (final (:event, :counters) in summary.byEvent)
                (
                  label: event?.label(l10n) ?? l10n.smsSummaryOther,
                  counters: counters,
                ),
            ],
          ),
        ],
        if (summary.bySource.isNotEmpty) ...[
          gap,
          SectionDivider(label: l10n.smsSummaryBySource),
          gap,
          SmsBreakdown(
            rows: [
              for (final (:source, :counters) in summary.bySource)
                (
                  label: source?.label(l10n) ?? l10n.smsSummaryOther,
                  counters: counters,
                ),
            ],
          ),
        ],
      ],
    );
  }
}
