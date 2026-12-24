import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/download_button.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_body.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_templates_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// One report (web `/reports/:key`): its period, filters, grouping, order and columns from the
/// catalog, the summary and the rows. In the header are the saved templates and the file: Excel or
/// PDF of the same request. Opened from the list empty, or from a figure of the analytics or a
/// point of "Needs attention" with their request ([link]).
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key, required this.link});

  final ReportLink link;

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  /// Bumped by a template: the search field above the rows starts again with the template's text.
  int _generation = 0;

  void _apply(ReportQuery query) {
    ref.read(reportQueryProvider(widget.link).notifier).set(query);
    setState(() => _generation++);
  }

  List<Widget> _actions(ReportDef report) {
    final l10n = context.l10n;
    final link = widget.link;
    final actions = ref.read(reportsActionsProvider);
    ReportQuery query() => ref.read(reportQueryProvider(link));
    return [
      ReportTemplatesButton(report: report, link: link, onApply: _apply),
      const SizedBox(width: AppSpacing.s2),
      DownloadButton(
        choices: [
          (
            label: l10n.reportsExcel,
            icon: LucideIcons.fileSpreadsheet,
            load: () => actions.export(report.key, query()),
          ),
          (
            label: l10n.reportsPdf,
            icon: LucideIcons.fileText,
            load: () => actions.pdf(report.key, query()),
          ),
        ],
      ),
      const SizedBox(width: AppSpacing.screenH),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final link = widget.link;
    final report = ref.watch(reportDefProvider(link.reportKey));
    final def = report.value;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(def?.title ?? l10n.reportsTitle),
        actions: def == null ? null : _actions(def),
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
            : ReportBody(key: ValueKey(_generation), report: def, link: link),
      ),
    );
  }
}
