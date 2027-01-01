import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_history_menu_item.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_history_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_step_busy_provider.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_steps.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_reason_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

enum _RecordAction { recalculate, approveStale, history, unapprove }

/// The "⋯" of a record: what is not its next step. Count again, approve without counting again when
/// the data changed, the change history, take the approval back. Shut while a step of the record is
/// on its way to the server.
class SalaryRecordMoreButton extends ConsumerWidget {
  const SalaryRecordMoreButton({super.key, required this.record});

  final PayrollRecord record;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final role = ref.read(currentRoleProvider);
    final readOnly = ref.read(isReadOnlyProvider);
    final history = canViewAuditHistory(role);
    // A paused subscription shuts every step, but the history is only read.
    if (readOnly && !history) {
      ScaffoldMessenger.of(context)
          .showWarning(l10n.subscriptionReadOnlyBanner);
      return;
    }
    final calculated = record.status == PayrollStatus.calculated;
    bool allows(AppAction action) => !readOnly && can(role, action);
    final action = await showAppMenu<_RecordAction>(
      context,
      items: [
        // On a stale record it is the button under the card.
        if (calculated &&
            !record.isStale &&
            allows(AppAction.financeSalaryCalculate))
          AppMenuItem(
            value: _RecordAction.recalculate,
            label: l10n.salaryRecalculate,
            icon: LucideIcons.refreshCw,
          ),
        if (calculated &&
            record.isStale &&
            record.netAmount >= 0 &&
            allows(AppAction.financeSalaryApprove))
          AppMenuItem(
            value: _RecordAction.approveStale,
            label: l10n.salaryApproveStale,
            icon: LucideIcons.check,
          ),
        if (history)
          auditHistoryMenuItem(
            l10n,
            _RecordAction.history,
            // The card's own "История" is the steps of the month.
            label: l10n.auditTitle,
          ),
        if (record.status == PayrollStatus.approved &&
            allows(AppAction.financeSalaryUnapprove))
          AppMenuItem(
            value: _RecordAction.unapprove,
            label: l10n.salaryUnapprove,
            icon: LucideIcons.undo2,
            danger: true,
          ),
      ],
    );
    if (action == null || !context.mounted) return;
    final actions = ref.read(salaryActionsProvider);
    final busy = ref.read(salaryStepBusyProvider(record.personMonth).notifier);
    Future<void> whileBusy(Future<void> Function() request) =>
        busy.run(request, recordId: record.id);
    switch (action) {
      case _RecordAction.recalculate:
        await whileBusy(
          () => runSalaryStep(
            context,
            () => actions.recalculate(record),
            done: l10n.salaryCalculated,
          ),
        );
      case _RecordAction.approveStale:
        await approveSalary(
          context,
          ref,
          recordId: record.id,
          netAmount: record.netAmount,
          roundedNetAmount: record.roundedNetAmount,
          unconfirmedLessons: record.unconfirmedLessonCount,
          whileBusy: whileBusy,
        );
      case _RecordAction.history:
        await AuditHistorySheet.show(
          context,
          entityType: 'PayrollRecord',
          entityId: record.id,
          title: record.fullName,
        );
      case _RecordAction.unapprove:
        await SalaryReasonSheet.show(
          context,
          title: l10n.salaryUnapprove,
          message: l10n.salaryUnapproveMessage,
          submitLabel: l10n.salaryUnapprove,
          done: l10n.salaryEventUnapproved,
          danger: true,
          onSubmit: (reason) => actions.unapprove(record.id, reason),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(currentRoleProvider);
    final readOnly = ref.watch(isReadOnlyProvider);
    final history = canViewAuditHistory(role);
    final calculated = record.status == PayrollStatus.calculated;
    bool allows(AppAction action) => !readOnly && can(role, action);
    final hasAny =
        history ||
        (calculated &&
            !record.isStale &&
            allows(AppAction.financeSalaryCalculate)) ||
        (calculated &&
            record.isStale &&
            record.netAmount >= 0 &&
            allows(AppAction.financeSalaryApprove)) ||
        (record.status == PayrollStatus.approved &&
            allows(AppAction.financeSalaryUnapprove));
    if (!hasAny) return const SizedBox.shrink();
    final busy = ref.watch(salaryStepBusyProvider(record.personMonth));
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.screenH),
      child: Builder(
        // The menu hangs from the button itself, so it needs the button's own context.
        builder: (buttonContext) => AppIconButton(
          icon: LucideIcons.ellipsis,
          tooltip: context.l10n.salaryMoreActions,
          onPressed: busy ? null : () => _open(buttonContext, ref),
        ),
      ),
    );
  }
}
