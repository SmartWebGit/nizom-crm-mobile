import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_run.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/report_value_format.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One row of a report on a phone: a table row turned into a card. The first column (the name, the
/// day, the group's title) is the heading, a status column a badge beside it, the rest
/// "column — value" lines in the server's order.
class ReportRowCard extends StatelessWidget {
  const ReportRowCard({super.key, required this.columns, required this.row});

  final List<ReportColumn> columns;
  final ReportRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (columns.isEmpty) return const SizedBox.shrink();
    final head = columns.first;
    final statuses = [
      for (final column in columns.skip(1))
        if (column.type == ReportValueType.status)
          ?reportStatus(row.values[column.key]),
    ];

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  formatReportValue(l10n, head.type, row.values[head.key]),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              for (final status in statuses) ...[
                const SizedBox(width: AppSpacing.s2),
                StatusBadge(label: status.text, tone: status.tone),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.s1),
          for (final column in columns.skip(1))
            if (column.type != ReportValueType.status)
              FinanceLine(
                label: column.title,
                value: formatReportValue(
                  l10n,
                  column.type,
                  row.values[column.key],
                ),
              ),
        ],
      ),
    );
  }
}
