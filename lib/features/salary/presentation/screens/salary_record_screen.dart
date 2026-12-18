import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_block_skeleton.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_adjustment_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_adjustment_tile.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_amounts_card.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_event_row.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_line_tile.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_payslip_button.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_reason_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_record_actions.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// A person's pay for a month: the sum and how it adds up, the lines, the bonuses, fines and
/// advances, the history, and the next step (count, approve, pay, take back).
class SalaryRecordScreen extends ConsumerWidget {
  const SalaryRecordScreen({super.key, required this.recordId});

  final int recordId;

  Future<void> _refresh(WidgetRef ref) async {
    try {
      final _ = await ref.refresh(payrollRecordProvider(recordId).future);
    } on Object {
      // The screen shows the error with "Retry"; the pull gesture just ends.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    const sectionGap = SizedBox(height: AppSpacing.s4);
    const gap = SizedBox(height: AppSpacing.s2);
    final record = ref.watch(payrollRecordProvider(recordId));
    final isReadOnly = ref.watch(isReadOnlyProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.salaryRecordTitle),
      ),
      body: AsyncValueView<PayrollRecord>(
        value: record,
        onRetry: () => ref.invalidate(payrollRecordProvider(recordId)),
        loading: ListView(
          padding: context.screenPadding,
          children: const [
            ProfileBlockSkeleton(lines: 2),
            SizedBox(height: AppSpacing.s4),
            ProfileBlockSkeleton(lines: 4),
          ],
        ),
        data: (record) => AppRefresh(
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: context.screenPadding,
            children: [
              Text(record.fullName, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.s1),
              Row(
                children: [
                  Text(
                    formatMonthYear(l10n, record.month, record.year),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  StatusBadge(
                    label: record.status.label(l10n),
                    tone: record.status.tone,
                  ),
                ],
              ),
              if (record.isStale || record.correctionWarnings > 0) ...[
                gap,
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.s3),
                  child: Row(
                    children: [
                      const Icon(LucideIcons.triangleAlert),
                      const SizedBox(width: AppSpacing.s2),
                      Expanded(
                        child: Text(
                          record.isStale
                              ? l10n.salaryIssueStale
                              : l10n.salaryIssueCorrections(
                                  record.correctionWarnings,
                                ),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              sectionGap,
              SalaryAmountsCard(record: record),
              if (record.lines.isNotEmpty) ...[
                sectionGap,
                SectionDivider(label: l10n.salaryLinesTitle),
                gap,
                for (final line in record.lines) ...[
                  SalaryLineTile(line: line),
                  gap,
                ],
              ],
              sectionGap,
              SectionDivider(label: l10n.salaryAdjustmentsTitle),
              gap,
              if (record.adjustments.isEmpty)
                Text(
                  l10n.salaryAdjustmentsEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              for (final adjustment in record.adjustments) ...[
                SalaryAdjustmentTile(
                  adjustment: adjustment,
                  onDelete: () {
                    if (isReadOnly) {
                      ScaffoldMessenger.of(context)
                          .showWarning(l10n.subscriptionReadOnlyBanner);
                      return;
                    }
                    SalaryReasonSheet.show(
                      context,
                      title: l10n.salaryAdjustmentDelete,
                      message: l10n.salaryAdjustmentDeleteMessage,
                      submitLabel: l10n.salaryAdjustmentDelete,
                      danger: true,
                      onSubmit: (reason) => ref
                          .read(salaryActionsProvider)
                          .deleteAdjustment(adjustment, record.id, reason),
                    );
                  },
                ),
                gap,
              ],
              if (!record.isLocked) ...[
                gap,
                AppButton(
                  label: l10n.salaryAdjustmentAdd,
                  variant: AppButtonVariant.outline,
                  icon: LucideIcons.plus,
                  locked: isReadOnly,
                  onPressed: () =>
                      SalaryAdjustmentSheet.show(context, recordId: record.id),
                ),
              ],
              if (record.events.isNotEmpty) ...[
                sectionGap,
                SectionDivider(label: l10n.salaryHistoryTitle),
                gap,
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s3,
                    vertical: AppSpacing.s2,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final event in record.events.take(8))
                        SalaryEventRow(event: event),
                    ],
                  ),
                ),
              ],
              sectionGap,
              SalaryRecordActions(record: record),
              if (record.status.value >= PayrollStatus.calculated.value &&
                  record.status != PayrollStatus.cancelled) ...[
                gap,
                SalaryPayslipButton(
                  label: l10n.salaryPayslip,
                  recordId: record.id,
                  fileName:
                      'payslip-${record.fullName}-${record.month.toString().padLeft(2, '0')}.${record.year}.pdf',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
