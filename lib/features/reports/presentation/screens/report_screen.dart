import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_body.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// One report (web `/reports/:key`): its period, filters and grouping from the catalog, the summary
/// and the rows, and "Excel". Opened from the list empty, or from a figure of the analytics or a
/// point of "Needs attention" with their request ([link]).
class ReportScreen extends ConsumerWidget {
  const ReportScreen({super.key, required this.link});

  final ReportLink link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final report = ref.watch(reportDefProvider(link.reportKey));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(report.value?.title ?? l10n.reportsTitle),
      ),
      body: AsyncValueView<ReportDef?>(
        value: report,
        onRetry: () => ref.invalidate(reportsCatalogProvider),
        loading: Padding(
          padding: context.screenPadding,
          child: const SkeletonTileList(avatar: false),
        ),
        data: (def) => def == null
            ? EmptyState(message: l10n.reportsNotFound, icon: LucideIcons.fileX)
            : ReportBody(report: def, link: link),
      ),
    );
  }
}
