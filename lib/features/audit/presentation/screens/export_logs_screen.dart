import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_catalog.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_logs.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_labels.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/providers/audit_providers.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_journal_scaffold.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/export_log_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

const _skeletonExport = ExportLog(
  id: 0,
  exportType: 'students',
  userName: 'Manager Name',
  rowCount: 148,
  columnCount: 5,
);

/// "Export log": who exported which list, when, how many rows and columns.
class ExportLogsScreen extends ConsumerWidget {
  const ExportLogsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(auditExportFilterProvider);
    final notifier = ref.read(auditExportFilterProvider.notifier);
    final showBranch =
        ref.watch(currentRoleProvider) == Role.superAdmin &&
        ref.watch(centerIdFilterProvider) == null;
    return AuditJournalScaffold(
      title: l10n.auditExportTitle,
      hint: l10n.auditExportHint,
      period: filter.period,
      onPeriod: notifier.setPeriod,
      filters: [
        FilterOptionChip<String>(
          title: l10n.auditExportFilterType,
          value: filter.value,
          options: [
            for (final type in auditExportTypes)
              FilterOption(value: type, label: auditExportLabel(l10n, type)),
          ],
          onChanged: notifier.setValue,
        ),
      ],
      list: PagedListView<ExportLog>(
        value: ref.watch(exportLogsProvider),
        padding: const EdgeInsets.all(AppSpacing.screenH),
        separatorHeight: AppSpacing.s1h,
        emptyMessage: l10n.auditExportEmpty,
        placeholder: _skeletonExport,
        onRefresh: () => ref.refresh(exportLogsProvider.future),
        onLoadMore: () => ref.read(exportLogsProvider.notifier).loadMore(),
        itemBuilder: (context, log) =>
            ExportLogRow(log: log, showBranch: showBranch),
      ),
    );
  }
}
