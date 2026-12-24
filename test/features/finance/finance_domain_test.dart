import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_filter.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/domain/monthly_report.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_actions.dart';

void main() {
  group('the periods count by Dushanbe days', () {
    final now = DateTime(2026, 3, 1, 9);

    test('yesterday crosses the month', () {
      final range = FinancePeriod.yesterday.range(now);
      expect(range.from, DateTime(2026, 2, 28));
      expect(range.to, DateTime(2026, 2, 28));
    });

    test('this month runs to today, last month to its last day', () {
      expect(FinancePeriod.thisMonth.range(now).from, DateTime(2026, 3));
      expect(FinancePeriod.thisMonth.range(now).to, DateTime(2026, 3));
      final last = FinancePeriod.lastMonth.range(DateTime(2026, 1, 15));
      expect(last.from, DateTime(2025, 12));
      expect(last.to, DateTime(2025, 12, 31));
    });
  });

  test('the days of a link read as the quick pick they are, or as days', () {
    ({String from, String to}) days(FinancePeriod period) {
      final range = period.range();
      return (from: formatApiDate(range.from), to: formatApiDate(range.to));
    }

    final last = days(FinancePeriod.lastMonth);
    expect(
      FinancePeriod.fromLink(from: last.from, to: last.to),
      FinancePeriod.lastMonth,
    );
    final yesterday = days(FinancePeriod.yesterday).from;
    expect(FinancePeriod.fromLink(from: yesterday), FinancePeriod.yesterday);

    final other = FinancePeriod.fromLink(from: '2025-03-02', to: '2025-03-04');
    expect(other!.isCustom, isTrue);
    expect(days(other), (from: '2025-03-02', to: '2025-03-04'));
    expect(FinancePeriod.fromLink(from: 'завтра'), isNull);
  });

  test('"online" is every method but cash; "unknown" sends none', () {
    expect(CashFlowMethodFilter.cash.methods, [PaymentMethod.cash]);
    expect(
      CashFlowMethodFilter.online.methods,
      isNot(contains(PaymentMethod.cash)),
    );
    expect(CashFlowMethodFilter.unknown.methods, isEmpty);
  });

  group('a line of the income or expenses', () {
    test("a student's top-up may be cancelled, a cancellation may not", () {
      final topUp = CashFlowRow.fromJson(const {
        'id': 11,
        'studentId': 52,
        'amount': 500,
        'typeKey': 'TopUp',
        'performedByName': 'Система',
      });
      expect(topUp.canBeReversed, isTrue);
      expect(topUp.cashierName, isNull);
      expect(topUp.hasTime, isTrue);

      final reversal = topUp.copyWith(reversesTransactionId: 10);
      expect(reversal.canBeReversed, isFalse);
      expect(topUp.copyWith(isReversed: true).canBeReversed, isFalse);
      // An old cancellation without the link is still a cancellation.
      final oldReversal = topUp.copyWith(typeKey: 'AntiGravityTopUpReversal');
      expect(oldReversal.isReversal, isTrue);
      expect(oldReversal.canBeReversed, isFalse);
    });

    test('a manual line has a category and no student', () {
      final manual = CashFlowRow.fromJson(const {
        'id': 12,
        'amount': -200,
        'typeKey': 'ManualExpense',
        'category': 102,
      });
      expect(manual.category, TransactionCategory.rent);
      expect(manual.canBeReversed, isFalse);
    });
  });

  test('the manual categories are the ones the server takes by hand', () {
    expect(
      [for (final c in TransactionCategory.manualIncome) c.value],
      [2, 3, 4, 99],
    );
    expect(
      [for (final c in TransactionCategory.manualExpense) c.value],
      [102, 103, 104, 105, 106, 107, 199],
    );
  });

  test("an admin's month report has no salaries; missing parts read as "
      'zeros', () {
    final report = MonthlyReport.fromJson(const {
      'summary': {'cashIncome': 1000, 'netCashFlow': null},
      'payroll': null,
      'notice': 'Зарплаты скрыты',
    });
    expect(report.payroll, isNull);
    expect(report.summary.cashIncome, 1000);
    expect(report.summary.netCashFlow, isNull);
    expect(report.notice, isNotNull);
    expect(report.debtors.debtorsCount, 0);
    expect(report.reconciliation.checks, isEmpty);
  });

  test('the cash control sums a cashier\'s top-ups by every method', () {
    final summary = CashControlSummary.fromJson(const {
      'totals': {'topUpCash': 100, 'topUpNonCash': 50, 'topUpUnknownMethod': 5},
      'cashiers': [
        {'userId': 7, 'name': 'Каримова Мадина', 'topUpCash': 100},
      ],
      'smsProblems': 2,
    });
    expect(summary.totals.topUpTotal, 155);
    expect(summary.cashiers.single.topUpTotal, 100);
    expect(summary.smsProblems, 2);
  });

  group('who may move money', () {
    test('a debt is forgiven by a manager or a super admin only', () {
      expect(canWriteOffDebts(Role.manager, pickedCenterId: null), isTrue);
      expect(canWriteOffDebts(Role.superAdmin, pickedCenterId: 3), isTrue);
      expect(canWriteOffDebts(Role.superAdmin, pickedCenterId: null), isFalse);
      expect(canWriteOffDebts(Role.admin, pickedCenterId: null), isFalse);
      expect(canWriteOffDebts(Role.mentor, pickedCenterId: null), isFalse);
    });

    test('a super admin books money only with a branch picked', () {
      expect(canBookTransactions(Role.admin, pickedCenterId: null), isTrue);
      expect(
        canBookTransactions(Role.superAdmin, pickedCenterId: null),
        isFalse,
      );
      expect(canBookTransactions(Role.superAdmin, pickedCenterId: 3), isTrue);
      expect(canBookTransactions(Role.mentor, pickedCenterId: null), isFalse);
    });

    test('the day and the month of the till are open to the staff', () {
      for (final path in ['/finance/day', '/finance/month']) {
        expect(canAccessPath(Role.admin, path), isTrue);
        expect(canAccessPath(Role.manager, path), isTrue);
        expect(canAccessPath(Role.mentor, path), isFalse);
        expect(canAccessPath(Role.student, path), isFalse);
      }
      expect(canAccessPath(Role.admin, '/debt-write-offs'), isTrue);
    });
  });
}
