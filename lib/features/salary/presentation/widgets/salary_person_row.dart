import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_history_menu_item.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_history_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_adjustment.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_target.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_step_busy_provider.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_steps.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_adjustment_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_pay_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_row_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

enum _RowAction {
  calculate,
  approve,
  pay,
  recalculate,
  advance,
  bonus,
  lessons,
  history,
  card,
}

/// One person of the month. A tap opens the record; there is none before the first calculation, so
/// then it opens the same menu a long press does: the next step, an advance, a bonus or a fine, the
/// unmarked lessons, the change history, the person's card (the web's buttons and "⋯" of a row).
class SalaryPersonRow extends ConsumerWidget {
  const SalaryPersonRow({super.key, required this.row});

  final PayrollCloseRow row;

  String? get _cardPath => switch (row) {
    PayrollCloseRow(:final mentorId?) => AppRoutes.mentorCard(mentorId),
    PayrollCloseRow(:final employeeUserId?) => AppRoutes.employeeCard(
      employeeUserId,
    ),
    _ => null,
  };

  List<AppMenuItem<_RowAction>> _items(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final month = ref.read(reportMonthProvider);
    final role = ref.read(currentRoleProvider);
    final readOnly = ref.read(isReadOnlyProvider);
    bool allows(AppAction action) => !readOnly && can(role, action);
    final card = _cardPath;
    final open = !row.isLocked;
    final calculated = row.status == PayrollStatus.calculated;
    final recalculate = AppMenuItem(
      value: _RowAction.recalculate,
      label: l10n.salaryRecalculate,
      icon: LucideIcons.refreshCw,
    );
    return [
      if (open && !calculated && allows(AppAction.financeSalaryCalculate))
        AppMenuItem(
          value: _RowAction.calculate,
          label: l10n.salaryCalculate,
          icon: LucideIcons.calculator,
        ),
      if (calculated && row.isStale && allows(AppAction.financeSalaryCalculate))
        recalculate,
      // A negative sum cannot be approved: it is carried over or corrected in the record.
      if (calculated &&
          row.netAmount >= 0 &&
          allows(AppAction.financeSalaryApprove))
        AppMenuItem(
          value: _RowAction.approve,
          label: row.isStale ? l10n.salaryApproveStale : l10n.salaryApprove,
          icon: LucideIcons.check,
        ),
      if (row.status == PayrollStatus.approved &&
          allows(AppAction.financeSalaryPay))
        AppMenuItem(
          value: _RowAction.pay,
          label: l10n.salaryPay,
          icon: LucideIcons.wallet,
        ),
      if (calculated &&
          !row.isStale &&
          allows(AppAction.financeSalaryCalculate))
        recalculate,
      if (open && allows(AppAction.financeSalaryAdjust)) ...[
        AppMenuItem(
          value: _RowAction.advance,
          label: l10n.salaryAdvanceAction,
          icon: LucideIcons.banknote,
        ),
        if (row.recordId != null)
          AppMenuItem(
            value: _RowAction.bonus,
            label: l10n.salaryBonusAction,
            icon: LucideIcons.gift,
          ),
      ],
      if (row.isMentor &&
          row.unconfirmedLessonCount > 0 &&
          // The list of unmarked lessons stops at yesterday.
          isBeforeDushanbeToday(DateTime(month.year, month.month)) &&
          role != null &&
          canAccessPath(role, AppRoutes.unmarkedLessons))
        AppMenuItem(
          value: _RowAction.lessons,
          label: l10n.unmarkedTitle,
          icon: LucideIcons.listChecks,
        ),
      if (row.recordId != null && canViewAuditHistory(role))
        auditHistoryMenuItem(l10n, _RowAction.history),
      if (card != null && role != null && canAccessPath(role, card))
        AppMenuItem(
          value: _RowAction.card,
          label: row.isMentor
              ? l10n.salaryRowMentorCard
              : l10n.salaryRowEmployeeCard,
          icon: LucideIcons.userRound,
        ),
    ];
  }

  Future<void> _openMenu(BuildContext context, WidgetRef ref) async {
    final items = _items(context, ref);
    if (items.isEmpty) {
      ScaffoldMessenger.of(context)
          .showWarning(context.l10n.subscriptionReadOnlyBanner);
      return;
    }
    final action = await showAppMenu(context, items: items);
    if (action == null || !context.mounted) return;
    await _do(context, ref, action);
  }

  Future<void> _do(
    BuildContext context,
    WidgetRef ref,
    _RowAction action,
  ) async {
    final l10n = context.l10n;
    final month = ref.read(reportMonthProvider);
    final actions = ref.read(salaryActionsProvider);
    // The sum is a grey block while the server counts, not while the person is in a sheet.
    final whileBusy = ref
        .read(
          salaryStepBusyProvider(
            row.personMonth(month: month.month, year: month.year),
          ).notifier,
        )
        .run;
    switch (action) {
      case _RowAction.calculate || _RowAction.recalculate:
        await whileBusy(
          () => runSalaryStep(
            context,
            () => actions.calculateRow(row),
            done: l10n.salaryCalculated,
          ),
        );
      case _RowAction.approve:
        await approveSalary(
          context,
          ref,
          recordId: row.recordId!,
          netAmount: row.netAmount,
          roundedNetAmount: row.roundedNetAmount,
          unconfirmedLessons: row.unconfirmedLessonCount,
          whileBusy: whileBusy,
        );
      case _RowAction.pay:
        await SalaryPaySheet.show(
          context,
          recordIds: [row.recordId!],
          amount: row.netAmount,
        );
      case _RowAction.advance || _RowAction.bonus:
        await SalaryAdjustmentSheet.add(
          context,
          target: PayrollTarget.ofRow(
            row,
            month: month.month,
            year: month.year,
          ),
          // "Премия или штраф" leaves the kind to the form.
          type: action == _RowAction.advance
              ? PayrollAdjustmentType.advance
              : null,
          personName: row.fullName,
          isDraft: row.isNotCalculated,
        );
      case _RowAction.lessons:
        await context.push(
          AppRoutes.unmarkedLessonsOf(
            mentorId: row.mentorId!,
            month: month.month,
            year: month.year,
          ),
        );
        // Lessons marked there are paid for, so the month has to be looked at again.
        actions.reload();
      case _RowAction.history:
        await AuditHistorySheet.show(
          context,
          entityType: 'PayrollRecord',
          entityId: row.recordId!,
          title: row.fullName,
        );
      case _RowAction.card:
        await context.push(_cardPath!);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(reportMonthProvider);
    final busy = ref.watch(
      salaryStepBusyProvider(
        row.personMonth(month: month.month, year: month.year),
      ),
    );
    // Not `null` while busy: a row that is held would take it for a tap and open the card.
    void openMenu() {
      if (!busy) unawaited(_openMenu(context, ref));
    }

    final now = dushanbeNow();
    final isPastMonth =
        month.year < now.year ||
        (month.year == now.year && month.month < now.month);
    return SalaryRowTile(
      row: row,
      busy: busy,
      isPastMonth: isPastMonth,
      onTap: switch (row.recordId) {
        final id? => () => context.push(AppRoutes.salaryRecord(id)),
        null => openMenu,
      },
      onLongPress: openMenu,
    );
  }
}
