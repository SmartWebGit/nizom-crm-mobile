import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/server_file.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/reports/data/report_templates_repository.dart';
import 'package:nizom_crm_mobile/features/reports/data/reports_repository.dart';
import 'package:nizom_crm_mobile/features/reports/domain/attention_item.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_analytics.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_run.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_template.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// Rows of a report per page (the server allows up to 200).
const int reportPageSize = 30;

/// Every report the role may run, in the server's order.
final reportsCatalogProvider = FutureProvider.autoDispose<List<ReportDef>>(
  (ref) => ref.watch(reportsRepositoryProvider).catalog(),
);

/// One report of the catalog; `null` when the role has no such report.
final reportDefProvider = FutureProvider.autoDispose.family<ReportDef?, String>(
  (ref, key) async {
    final catalog = await ref.watch(reportsCatalogProvider.future);
    for (final report in catalog) {
      if (report.key == key) return report;
    }
    return null;
  },
);

/// What a report is asked for now: the link's request at first, then the user's period, filters
/// and grouping.
class ReportQueryController extends Notifier<ReportQuery> {
  ReportQueryController(this.link);

  final ReportLink link;

  @override
  ReportQuery build() => link.query;

  void set(ReportQuery query) => state = query;
}

final reportQueryProvider = NotifierProvider.autoDispose
    .family<ReportQueryController, ReportQuery, ReportLink>(
      ReportQueryController.new,
    );

/// The first page of a report with its texts and summary; the rows notifier reuses its rows.
final reportFirstPageProvider = FutureProvider.autoDispose
    .family<ReportRun, ReportLink>(
      (ref, link) => ref
          .watch(reportsRepositoryProvider)
          .run(
            link.reportKey,
            ref.watch(reportQueryProvider(link)),
            pageNumber: 1,
            pageSize: reportPageSize,
            centerId: ref.watch(centerIdFilterProvider),
          ),
    );

/// Every row of a report loaded so far, page by page.
class ReportRowsNotifier extends PagedNotifier<ReportRow> {
  ReportRowsNotifier(this.link);

  final ReportLink link;

  /// Its first page comes with the texts and the summary, and a run is heavy: not by itself.
  @override
  bool get keepsPages => false;

  @override
  Future<PagedState<ReportRow>> build() {
    // Not awaited: a run that fails must fail in `loadFirstPage`, which waits for the same future.
    ref.watch(reportFirstPageProvider(link).future);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<ReportRow>> fetchPage(
    int pageNumber,
    int pageSize,
  ) async {
    if (pageNumber == 1) {
      return (await ref.read(reportFirstPageProvider(link).future)).page;
    }
    final run = await ref
        .read(reportsRepositoryProvider)
        .run(
          link.reportKey,
          ref.read(reportQueryProvider(link)),
          pageNumber: pageNumber,
          pageSize: reportPageSize,
          centerId: ref.read(centerIdFilterProvider),
        );
    return run.page;
  }
}

final reportRowsProvider = AsyncNotifierProvider.autoDispose
    .family<ReportRowsNotifier, PagedState<ReportRow>, ReportLink>(
      ReportRowsNotifier.new,
    );

/// The values of a list filter: its source and the JSON of the filters it depends on (a record, so
/// equal requests share one load).
typedef ReportOptionsArgs = ({String source, String depends});

/// [args] for [source] with the [depends] values of the other filters.
ReportOptionsArgs reportOptionsArgs(
  String source,
  Map<String, Object?> depends,
) => (source: source, depends: jsonEncode(depends));

final reportOptionsProvider = FutureProvider.autoDispose
    .family<List<ReportOption>, ReportOptionsArgs>(
      (ref, args) => ref
          .watch(reportsRepositoryProvider)
          .options(
            args.source,
            depends: (jsonDecode(args.depends) as Map).cast<String, Object?>(),
            centerId: ref.watch(centerIdFilterProvider),
          ),
    );

/// The period of the analytics: this month at first.
class AnalyticsPeriodController extends Notifier<FinancePeriod> {
  @override
  FinancePeriod build() => FinancePeriod.thisMonth;

  void set(FinancePeriod period) => state = period;
}

final analyticsPeriodProvider =
    NotifierProvider.autoDispose<AnalyticsPeriodController, FinancePeriod>(
      AnalyticsPeriodController.new,
    );

/// The analytics of a period (up to [ReportAnalytics.maxDays] days) against the one before.
final periodAnalyticsProvider = FutureProvider.autoDispose
    .family<ReportAnalytics, FinancePeriod>((ref, period) {
      final range = period.range();
      return ref
          .watch(reportsRepositoryProvider)
          .analytics(
            from: range.from,
            to: range.to,
            centerId: ref.watch(centerIdFilterProvider),
          );
    });

/// What needs attention in the branch today.
final attentionProvider = FutureProvider.autoDispose<List<AttentionItem>>(
  (ref) => ref
      .watch(reportsRepositoryProvider)
      .attention(centerId: ref.watch(centerIdFilterProvider)),
);

/// The saved templates of a report: the person's own and the branch's shared ones.
final reportTemplatesProvider = FutureProvider.autoDispose
    .family<List<ReportTemplate>, String>(
      (ref, reportKey) => ref
          .watch(reportTemplatesRepositoryProvider)
          .list(reportKey, centerId: ref.watch(centerIdFilterProvider)),
    );

/// What the report screens do besides reading: the files of a report and its templates.
class ReportsActions {
  ReportsActions(this._ref);

  final Ref _ref;

  Future<ExcelFile> export(String key, ReportQuery query) => _ref
      .read(reportsRepositoryProvider)
      .export(key, query, centerId: _center);

  Future<ServerFile> pdf(String key, ReportQuery query) =>
      _ref.read(reportsRepositoryProvider).pdf(key, query, centerId: _center);

  /// The analytics of the period on screen.
  Future<ServerFile> analyticsPdf(FinancePeriod period) {
    final range = period.range();
    return _ref
        .read(reportsRepositoryProvider)
        .analyticsPdf(from: range.from, to: range.to, centerId: _center);
  }

  /// Creates a template of [reportKey], or changes the one with [id].
  Future<void> saveTemplate(
    String reportKey,
    ReportTemplateDraft draft, {
    int? id,
  }) async {
    await _ref
        .read(reportTemplatesRepositoryProvider)
        .save(draft, reportKey: reportKey, id: id, centerId: _center);
    _ref.invalidate(reportTemplatesProvider(reportKey));
  }

  Future<void> deleteTemplate(String reportKey, int id) async {
    await _ref
        .read(reportTemplatesRepositoryProvider)
        .delete(id, centerId: _center);
    _ref.invalidate(reportTemplatesProvider(reportKey));
  }

  int? get _center => _ref.read(centerIdFilterProvider);
}

final reportsActionsProvider = Provider<ReportsActions>(ReportsActions.new);
