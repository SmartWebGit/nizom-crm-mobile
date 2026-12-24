import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/search_text.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_section.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/report_look.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_entry_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_empty_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// The reports of the catalog under the names of their sections. [query] keeps the ones with that
/// in the name, [section] only one section; under each name is what time the report covers.
class ReportCatalogList extends StatelessWidget {
  const ReportCatalogList({
    super.key,
    required this.reports,
    this.query = '',
    this.section,
  });

  final List<ReportDef> reports;
  final String query;
  final String? section;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sections = ReportSection.of([
      for (final report in reports)
        if ((section == null || report.section == section) &&
            matchesSearch(report.title, query))
          report,
    ]);
    if (sections.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s3),
        child: BlockEmptyCard(
          icon: LucideIcons.searchX,
          message: l10n.reportsSearchEmpty,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in sections) ...[
          const SizedBox(height: AppSpacing.s3),
          SectionDivider(label: group.title),
          for (final report in group.reports) ...[
            const SizedBox(height: AppSpacing.s1h),
            ReportEntryTile(
              icon: reportLook(report).icon,
              tone: reportLook(report).tone,
              title: report.title,
              subtitle: [
                report.period.type.caption(l10n),
                ?report.notice,
              ].join(' · '),
              onTap: () => context.push(AppRoutes.report(report.key)),
            ),
          ],
        ],
      ],
    );
  }
}
