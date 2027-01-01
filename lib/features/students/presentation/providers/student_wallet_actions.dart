import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/top_up_method.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/money_moved.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_wallet_account.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/wallet_history_provider.dart';
import 'package:nizom_crm_mobile/features/students/data/students_repository.dart';

final studentWalletActionsProvider = Provider<StudentWalletActions>(
  StudentWalletActions.new,
);

/// What the staff do with a student's wallet. After money moves, everything that shows it reloads
/// here, in one place: the card's wallet, groups and operations, the home's debts and every report
/// of the till ([reloadCashReports]).
class StudentWalletActions {
  StudentWalletActions(this._ref);

  final Ref _ref;

  /// Puts [amount] on the wallet of [studentId]; the server pays the due months from it.
  Future<StudentWalletAccount?> topUp({
    required int studentId,
    required String accountCode,
    required num amount,
    required TopUpMethod method,
    required String idempotencyKey,
    String notes = '',
  }) async {
    final wallet = await _ref
        .read(studentsRepositoryProvider)
        .topUp(
          accountCode: accountCode,
          amount: amount,
          method: method,
          idempotencyKey: idempotencyKey,
          notes: notes,
        );
    _reloadMoney(studentId);
    return wallet;
  }

  /// Gives [amount] back to the client from the wallet of [studentId], for [reason].
  Future<StudentWalletAccount?> withdraw({
    required int studentId,
    required String accountCode,
    required num amount,
    required TopUpMethod method,
    required String reason,
    required String idempotencyKey,
  }) async {
    final wallet = await _ref
        .read(studentsRepositoryProvider)
        .withdraw(
          accountCode: accountCode,
          amount: amount,
          method: method,
          reason: reason,
          idempotencyKey: idempotencyKey,
        );
    _reloadMoney(studentId);
    return wallet;
  }

  /// Cancels the wallet operation [operationId] of [studentId] for [reason]. Returns the amount
  /// actually returned on the reversal log, when the server includes it.
  Future<num?> reverse({
    required int studentId,
    required int operationId,
    required String reason,
    required String idempotencyKey,
  }) async {
    final returned = await _ref
        .read(studentsRepositoryProvider)
        .reverse(
          operationId: operationId,
          reason: reason,
          idempotencyKey: idempotencyKey,
        );
    _reloadMoney(studentId);
    return returned;
  }

  void _reloadMoney(int studentId) {
    reloadCashReports(_ref);
    _ref
      ..invalidate(studentWalletAccountProvider(studentId))
      ..invalidate(studentPaymentSummaryProvider(studentId))
      ..invalidate(studentGroupsOverviewProvider(studentId))
      ..invalidate(walletRecentLogsProvider(studentId))
      ..invalidate(walletHistoryProvider(studentId))
      ..invalidate(deskDebtsProvider)
      ..invalidate(deskUpcomingProvider)
      ..invalidate(debtorsProvider)
      ..invalidate(upcomingPaymentsProvider)
      ..invalidate(attentionProvider);
  }
}
