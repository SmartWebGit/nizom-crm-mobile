import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_column_spec.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_columns_sheet.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_filters_sheet.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_period_sheet.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_sort_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_chip_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

/// Above a report (web `ReportToolbar`): the search when the report has one, then one row of keys
/// that scrolls sideways — the period in the server's own wording, "Filters" with how many are
/// set, the grouping, the order and the columns. "Reset" gives the report back as it opens from
/// the list.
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
    final query = ref.watch(reportQueryProvider(link));
    void set(ReportQuery next) =>
        ref.read(reportQueryProvider(link).notifier).set(next);
    final search = report.search;
    final plain = ReportQuery(filters: report.onlySearch(query.filters));

    return AppFilterBar(
      inset: false,
      searchHint: search?.title,
      searchInitial: switch (query.filters[search?.key]) {
        final String text => text,
        _ => '',
      },
      onSearch: search == null
          ? null
          : (text) => set(
              query.withFilters(
                report.changeFilter(query.filters, search.key, text),
              ),
            ),
      chips: [
        ?_period(context, ref, query, set),
        ?_filters(context, query, set),
        ?_grouping(context, query, set),
        ?_sort(context, query, set),
        ?_columns(context, query, set),
      ],
      onReset: query == plain ? null : () => set(plain),
    );
  }

  Widget? _period(
    BuildContext context,
    WidgetRef ref,
    ReportQuery query,
    ValueChanged<ReportQuery> set,
  ) {
    if (report.period.type == ReportPeriodType.none) return null;
    final l10n = context.l10n;
    final title = ref.watch(reportFirstPageProvider(link)).value?.periodTitle;
    return FilterChipKey(
      label: title ?? l10n.periodTitle,
      icon: LucideIcons.calendarRange,
      active: query.hasPeriod,
      semanticLabel: title == null
          ? l10n.periodTitle
          : '${l10n.periodTitle}: $title',
      onTap: () async {
        final next = await ReportPeriodSheet.show(
          context,
          spec: report.period,
          query: query,
        );
        if (next != null) set(next);
      },
    );
  }

  Widget? _filters(
    BuildContext context,
    ReportQuery query,
    ValueChanged<ReportQuery> set,
  ) {
    if (report.filters.every((filter) => filter == report.search)) return null;
    final l10n = context.l10n;
    final active =
        query.activeFilters - report.onlySearch(query.filters).length;
    final label = active > 0
        ? l10n.reportsFiltersCount(active)
        : l10n.reportsFilters;
    return FilterChipKey(
      label: label,
      icon: LucideIcons.slidersHorizontal,
      active: active > 0,
      semanticLabel: label,
      onTap: () async {
        final next = await ReportFiltersSheet.show(
          context,
          report: report,
          filters: query.filters,
        );
        if (next != null) set(query.withFilters(next));
      },
    );
  }

  Widget? _grouping(
    BuildContext context,
    ReportQuery query,
    ValueChanged<ReportQuery> set,
  ) {
    if (report.groupings.isEmpty) return null;
    final l10n = context.l10n;
    final picked = report.groupings
        .where((grouping) => grouping.key == query.groupBy)
        .firstOrNull
        ?.title;
    return FilterChipKey(
      label: picked ?? l10n.reportsDetailed,
      icon: LucideIcons.chevronDown,
      active: picked != null,
      semanticLabel:
          '${l10n.reportsGroupBy}: ${picked ?? l10n.reportsDetailed}',
      onTap: () async {
        final choice = await showAppSheet<SheetChoice<String>>(
          context,
          builder: (_) => AppSelectSheet<String>(
            title: l10n.reportsGroupBy,
            value: query.groupBy,
            clearLabel: l10n.reportsDetailed,
            options: [
              for (final grouping in report.groupings)
                AppSelectOption(value: grouping.key, label: grouping.title),
            ],
          ),
        );
        if (choice != null && choice.value != query.groupBy) {
          set(query.withGroupBy(choice.value));
        }
      },
    );
  }

  Widget? _sort(
    BuildContext context,
    ReportQuery query,
    ValueChanged<ReportQuery> set,
  ) {
    final l10n = context.l10n;
    final columns = [
      for (final column in report.columnsFor(query.groupBy))
        if (column.sortable) column,
    ];
    if (columns.isEmpty) return null;
    final sort = query.sort;
    final picked = _titleOf(columns, sort?.key);
    return FilterChipKey(
      label: picked ?? l10n.groupsSortTitle,
      icon: sort == null
          ? LucideIcons.arrowUpDown
          : sort.descending
          ? LucideIcons.arrowDownWideNarrow
          : LucideIcons.arrowUpNarrowWide,
      active: picked != null,
      semanticLabel: picked == null
          ? l10n.groupsSortTitle
          : '${l10n.groupsSortTitle}: $picked',
      onTap: () async {
        final choice = await ReportSortSheet.show(
          context,
          columns: columns,
          value: sort,
          own: query.groupBy == null ? report.defaultSort : null,
        );
        if (choice != null) set(query.copyWith(sort: choice.value));
      },
    );
  }

  Widget? _columns(
    BuildContext context,
    ReportQuery query,
    ValueChanged<ReportQuery> set,
  ) {
    final l10n = context.l10n;
    final columns = report.columnsFor(query.groupBy);
    if (columns.every((column) => column.always)) return null;
    final picked = query.columns;
    final label = picked == null
        ? l10n.reportsColumns
        : l10n.reportsColumnsCount(picked.length);
    return FilterChipKey(
      label: label,
      icon: LucideIcons.columns3,
      active: picked != null,
      semanticLabel: label,
      onTap: () async {
        final choice = await ReportColumnsSheet.show(
          context,
          columns: columns,
          value: picked,
        );
        if (choice != null) set(query.copyWith(columns: choice.value));
      },
    );
  }

  static String? _titleOf(List<ReportColumnSpec> columns, String? key) =>
      columns.where((column) => column.key == key).firstOrNull?.title;
}
