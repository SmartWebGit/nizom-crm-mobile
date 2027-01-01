import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/finance/data/debt_write_offs_repository.dart';
import 'package:nizom_crm_mobile/features/finance/data/finance_repository.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/domain/transaction_draft.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/debt_write_offs_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/money_moved.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_payment_summary.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/student_wallet_actions.dart';

final financeActionsProvider = Provider<FinanceActions>(FinanceActions.new);

/// Who may forgive a debt: a Manager, and a SuperAdmin with a branch picked (without one the server
/// refuses, `nizom-docs/api/debt-write-offs.md`); an Admin only sees the journal.
bool canWriteOffDebts(Role? role, {required int? pickedCenterId}) =>
    role == Role.manager || (role == Role.superAdmin && pickedCenterId != null);

/// Who may book a manual income or expense here: `finance:transactions:create`, and a SuperAdmin
/// only with a branch picked (the server needs one).
bool canBookTransactions(Role? role, {required int? pickedCenterId}) =>
    can(role, AppAction.financeTransactionsCreate) &&
    (role != Role.superAdmin || pickedCenterId != null);

/// What the staff do with the branch's money. After money moves, every screen that shows it
/// reloads here, in one place.
class FinanceActions {
  FinanceActions(this._ref);

  final Ref _ref;

  /// Books a manual income or expense; [idempotencyKey] is one per filled form.
  Future<void> book(TransactionDraft draft, String idempotencyKey) async {
    await _ref
        .read(financeRepositoryProvider)
        .create(
          draft,
          idempotencyKey: idempotencyKey,
          centerId: _ref.read(centerIdFilterProvider),
        );
    _reloadMoney();
  }

  /// Cancels the student's wallet operation [row] for [reason]; the wallet's actions reload the
  /// money and return the reversal amount when present.
  Future<num?> reverse(
    CashFlowRow row, {
    required String reason,
    required String idempotencyKey,
  }) {
    return _ref
        .read(studentWalletActionsProvider)
        .reverse(
          studentId: row.studentId!,
          operationId: row.id,
          reason: reason,
          idempotencyKey: idempotencyKey,
        );
  }

  /// Forgives the unpaid month [charge] of [studentId] for [reason]; it cannot be undone.
  Future<void> writeOff({
    required int studentId,
    required DebtCharge charge,
    required String reason,
  }) async {
    await _ref
        .read(debtWriteOffsRepositoryProvider)
        .writeOff(charge: charge, reason: reason);
    _ref
      ..invalidate(studentPaymentSummaryProvider(studentId))
      ..invalidate(studentGroupsOverviewProvider(studentId))
      ..invalidate(debtWriteOffsProvider)
      ..invalidate(periodWriteOffsProvider)
      ..invalidate(dailyCashProvider)
      ..invalidate(studentDebtWriteOffsProvider(studentId))
      ..invalidate(deskDebtsProvider)
      ..invalidate(debtorsProvider)
      ..invalidate(attentionProvider)
      ..invalidate(monthlyReportProvider);
    reloadRosters(_ref);
    reloadCashControl(_ref);
  }

  void _reloadMoney() => reloadCashReports(_ref);
}
