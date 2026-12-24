import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_section.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/report_look.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_catalog_list.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_entry_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_chip_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// "Reports" (web `/reports`): the search and the sections on top, then the analytics and "Needs
/// attention", then every report the role may run. While something is searched for or one section
/// is picked, only the reports are left. The list is the server's catalog, so a new report comes
/// without an app update.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String _query = '';

  /// The key of the picked section.
  String? _section;

  void _pick(String section) =>
      setState(() => _section = _section == section ? null : section);

  List<Widget> _sectionChips(List<ReportDef> reports) => [
    for (final section in ReportSection.of(reports))
      FilterChipKey(
        label: section.title,
        icon: _section == section.key
            ? LucideIcons.x
            : reportSectionLook(section.key).icon,
        active: _section == section.key,
        semanticLabel: section.title,
        onTap: () => _pick(section.key),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const gap = SizedBox(height: AppSpacing.s1h);
    final catalog = ref.watch(reportsCatalogProvider);
    final narrowed = _query.trim().isNotEmpty || _section != null;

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
            AppFilterBar(
              inset: false,
              searchHint: l10n.reportsSearch,
              onSearch: (text) => setState(() => _query = text),
              chips: _sectionChips(catalog.value ?? const []),
            ),
            if (!narrowed) ...[
              const SizedBox(height: AppSpacing.s3),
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
            ],
            AsyncBlock<List<ReportDef>>(
              value: catalog,
              onRetry: () => ref.invalidate(reportsCatalogProvider),
              isEmpty: (reports) => reports.isEmpty,
              emptyMessage: l10n.reportsEmptyCatalog,
              emptyIcon: LucideIcons.fileChartColumn,
              loading: const Padding(
                padding: EdgeInsets.only(top: AppSpacing.s3),
                child: SkeletonTileList(),
              ),
              data: (reports) => ReportCatalogList(
                reports: reports,
                query: _query,
                section: _section,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
