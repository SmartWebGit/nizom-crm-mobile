import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_applied_filters.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_controls_bar.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_row_card.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_summary_card.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_empty_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_footer.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_group.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// One report: the controls, the summary and the rows as cards, in one scroll. The next page comes
/// when the end is near (as in every list); the summary and totals are over all pages already.
class ReportBody extends ConsumerWidget {
  const ReportBody({super.key, required this.report, required this.link});

  final ReportDef report;
  final ReportLink link;

  /// How close to the end (in pixels) the next page is asked for: about a screen of cards.
  static const double _prefetchExtent = 600;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = ref.watch(reportQueryProvider(link));
    final first = ref.watch(reportFirstPageProvider(link));
    final rows = ref.watch(reportRowsProvider(link));
    final notifier = ref.read(reportRowsProvider(link).notifier);
    final run = first.value;
    final data = rows.shown;
    const gap = SizedBox(height: AppSpacing.s2);

    final List<Widget> list;
    if (rows.hasError && !rows.isLoading) {
      list = [
        BlockErrorCard(
          message: errorMessage(l10n, rows.error!),
          onRetry: () => ref.invalidate(reportFirstPageProvider(link)),
        ),
      ];
    } else if (data == null || run == null) {
      list = const [SkeletonGroup(child: SkeletonTileList(avatar: false))];
    } else if (data.items.isEmpty) {
      list = [
        BlockEmptyCard(icon: LucideIcons.searchX, message: l10n.reportsNoRows),
      ];
    } else {
      list = [
        Text(
          l10n.reportsRowsCount(data.totalRecords),
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        for (final row in data.items) ...[
          gap,
          ReportRowCard(columns: run.columns, row: row),
        ],
        PagedListFooter(data: data, onRetry: notifier.loadMore),
      ];
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.axis == Axis.vertical &&
            notification.metrics.extentAfter < _prefetchExtent) {
          notifier.loadMore();
        }
        return false;
      },
      child: AppRefresh(
        onRefresh: () => ref.refresh(reportFirstPageProvider(link).future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.screenPadding,
          children: [
            ReportControlsBar(report: report, link: link),
            if (ReportAppliedFilters.of(report, query.filters).isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s2),
              ReportAppliedFilters(
                report: report,
                filters: query.filters,
                onChanged: (filters) => ref
                    .read(reportQueryProvider(link).notifier)
                    .set(query.withFilters(filters)),
              ),
            ],
            if (run != null && !first.isLoading && !first.hasError) ...[
              const SizedBox(height: AppSpacing.s3),
              ReportSummaryCard(run: run),
            ],
            const SizedBox(height: AppSpacing.s3),
            ...list,
          ],
        ),
      ),
    );
  }
}
