import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_entry_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Reports" (web `/reports`): the analytics and "Needs attention" on top, then every report the
/// role may run, by the server's sections. The list is the server's catalog, so a new report comes
/// without an app update.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  /// The catalog's reports by section, sections in the order they first come.
  static Map<String, List<ReportDef>> _bySection(List<ReportDef> reports) {
    final sections = <String, List<ReportDef>>{};
    for (final report in reports) {
      final title = report.sectionTitle.isEmpty
          ? report.section
          : report.sectionTitle;
      (sections[title] ??= []).add(report);
    }
    return sections;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    const gap = SizedBox(height: AppSpacing.s1h);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.reportsTitle),
      ),
      body: AppRefresh(
        onRefresh: () => ref.refresh(reportsCatalogProvider.future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.screenPadding,
          children: [
            ReportEntryTile(
              icon: LucideIcons.chartLine,
              tone: AppTone.info,
              title: l10n.reportsAnalyticsTitle,
              subtitle: l10n.reportsAnalyticsHint,
              onTap: () => context.push(AppRoutes.reportsAnalytics),
            ),
            gap,
            ReportEntryTile(
              icon: LucideIcons.triangleAlert,
              tone: AppTone.warning,
              title: l10n.reportsAttentionTitle,
              subtitle: l10n.reportsAttentionHint,
              onTap: () => context.push(AppRoutes.reportsAttention),
            ),
            const SizedBox(height: AppSpacing.s2),
            AsyncBlock<List<ReportDef>>(
              value: ref.watch(reportsCatalogProvider),
              onRetry: () => ref.invalidate(reportsCatalogProvider),
              isEmpty: (reports) => reports.isEmpty,
              emptyMessage: l10n.reportsEmptyCatalog,
              emptyIcon: LucideIcons.fileChartColumn,
              loading: const SkeletonTileList(),
              data: (reports) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final MapEntry(key: title, value: section) in _bySection(
                    reports,
                  ).entries) ...[
                    const SizedBox(height: AppSpacing.s3),
                    SectionDivider(label: title),
                    for (final report in section) ...[
                      gap,
                      ReportEntryTile(
                        icon: LucideIcons.fileChartColumn,
                        tone: AppTone.neutral,
                        title: report.title,
                        subtitle: report.notice,
                        onTap: () => context.push(AppRoutes.report(report.key)),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
