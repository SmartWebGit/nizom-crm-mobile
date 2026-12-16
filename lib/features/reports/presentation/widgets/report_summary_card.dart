import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_run.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/report_value_format.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// The figures over every row of the filter (`summary`), then the totals of the columns over all
/// pages, and the report's notice (salary not included...) under them.
class ReportSummaryCard extends StatelessWidget {
  const ReportSummaryCard({super.key, required this.run});

  final ReportRun run;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final notice = run.notice;
    final totals = [
      for (final column in run.columns)
        if (run.totals.containsKey(column.key)) column,
    ];
    if (run.summary.isEmpty && totals.isEmpty && notice == null) {
      return const SizedBox.shrink();
    }

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final figure in run.summary)
            FinanceLine(
              label: figure.title,
              value: formatReportValue(l10n, figure.type, figure.value),
            ),
          for (final column in totals)
            FinanceLine(
              label: l10n.reportsTotalOf(column.title),
              value: formatReportValue(
                l10n,
                column.type,
                run.totals[column.key],
              ),
              strong: true,
            ),
          if (notice != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s1),
              child: Text(
                notice,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
