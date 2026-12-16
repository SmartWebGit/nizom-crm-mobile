import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_filters_sheet.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_period_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

/// Above a report: its period (the server's own wording of it), "Filters" with how many are set,
/// the grouping ("Detailed" when none) and "Excel" with the same request.
class ReportControlsBar extends ConsumerWidget {
  const ReportControlsBar({
    super.key,
    required this.report,
    required this.link,
  });

  final ReportDef report;
  final ReportLink link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = ref.watch(reportQueryProvider(link));
    final controller = ref.read(reportQueryProvider(link).notifier);
    final periodTitle = ref
        .watch(reportFirstPageProvider(link))
        .value
        ?.periodTitle;
    final active = query.activeFilters;

    return Wrap(
      spacing: AppSpacing.s2,
      runSpacing: AppSpacing.s2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (report.period.type != ReportPeriodType.none)
          AppButton(
            label: periodTitle ?? l10n.periodTitle,
            icon: LucideIcons.calendarRange,
            variant: AppButtonVariant.outline,
            size: AppButtonSize.small,
            expanded: false,
            onPressed: () async {
              final next = await ReportPeriodSheet.show(
                context,
                spec: report.period,
                query: query,
              );
              if (next != null) controller.set(next);
            },
          ),
        if (report.filters.isNotEmpty)
          AppButton(
            label: active > 0
                ? l10n.reportsFiltersCount(active)
                : l10n.reportsFilters,
            icon: LucideIcons.slidersHorizontal,
            variant: active > 0
                ? AppButtonVariant.secondary
                : AppButtonVariant.outline,
            size: AppButtonSize.small,
            expanded: false,
            onPressed: () async {
              final next = await ReportFiltersSheet.show(
                context,
                report: report,
                filters: query.filters,
              );
              if (next != null) controller.set(query.withFilters(next));
            },
          ),
        if (report.groupings.isNotEmpty)
          FilterOptionChip<String>(
            title: l10n.reportsDetailed,
            value: query.groupBy,
            options: [
              for (final grouping in report.groupings)
                FilterOption(value: grouping.key, label: grouping.title),
            ],
            onChanged: (key) => controller.set(query.withGroupBy(key)),
          ),
        ExcelShareButton(
          load: () => ref
              .read(reportsActionsProvider)
              .export(report.key, ref.read(reportQueryProvider(link))),
        ),
      ],
    );
  }
}
