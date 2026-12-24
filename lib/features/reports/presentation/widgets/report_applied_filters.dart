import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/report_filter_text.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_options_loader.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_picked_chip.dart';

/// Every filter that is on, as a chip "Payment method: Cash ×" (web `ReportFilterChip`): what the
/// rows are narrowed by is in sight, and one tap takes a filter off. The search has its own field
/// and is not repeated here.
class ReportAppliedFilters extends StatelessWidget {
  const ReportAppliedFilters({
    super.key,
    required this.report,
    required this.filters,
    required this.onChanged,
  });

  final ReportDef report;
  final Map<String, Object?> filters;
  final ValueChanged<Map<String, Object?>> onChanged;

  /// The filters worth a chip: set, and not the search.
  static List<ReportFilterSpec> of(
    ReportDef report,
    Map<String, Object?> filters,
  ) => [
    for (final filter in report.filters)
      if (filter != report.search && isFilterSet(filters[filter.key])) filter,
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s2,
      runSpacing: AppSpacing.s2,
      children: [
        for (final filter in of(report, filters))
          ReportOptionsLoader(
            filter: filter,
            draft: filters,
            builder: (options, _) {
              final text = reportFilterText(
                context.l10n,
                filter,
                filters[filter.key],
                options: options,
              );
              return FilterPickedChip(
                label: text == null ? filter.title : '${filter.title}: $text',
                onClear: () =>
                    onChanged(report.changeFilter(filters, filter.key, null)),
              );
            },
          ),
      ],
    );
  }
}
