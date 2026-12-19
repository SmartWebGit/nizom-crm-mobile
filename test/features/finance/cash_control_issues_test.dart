import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/finance/data/cash_control_issues_repository.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';

import '../../support/fake_http_adapter.dart';

/// The lists behind the cash control's counters (`nizom-docs/api/cash-control.md`).
void main() {
  final from = DateTime(2026, 12, 2);
  final to = DateTime(2026, 12, 31);

  Map<String, dynamic> page(List<Map<String, dynamic>> rows) => {
    'pageNumber': 1,
    'pageSize': 20,
    'totalPages': 1,
    'totalRecords': rows.length,
    'data': rows,
  };

  group('why an SMS did not arrive', () {
    SmsProblemReason reason({int? status, int? skip, int? delivery}) =>
        SmsProblem.fromJson({
          'smsLogId': 1,
          'status': status,
          'skipReason': skip,
          'deliveryStatus': delivery,
        }).reason;

    test('skipped: by the skip reason', () {
      expect(reason(status: 4, skip: 0), SmsProblemReason.noPhone);
      expect(reason(status: 4, skip: 1), SmsProblemReason.disabled);
      expect(reason(status: 4, skip: 2), SmsProblemReason.disabled);
      expect(reason(status: 4, skip: 3), SmsProblemReason.invalidPhone);
      expect(reason(status: 4, skip: 5), SmsProblemReason.demoCenter);
      expect(reason(status: 4, skip: 9), SmsProblemReason.notSent);
    });

    test('blocked, failed and the delivery report', () {
      expect(reason(status: 2), SmsProblemReason.noBalance);
      expect(reason(status: 1), SmsProblemReason.failed);
      expect(reason(status: 3, delivery: 2), SmsProblemReason.undelivered);
      expect(reason(status: 3, delivery: 3), SmsProblemReason.expired);
      expect(reason(status: 3), SmsProblemReason.notSent);
    });
  });

  test('a suspicious phone keeps its reason and the students on it', () {
    final phone = SuspiciousPhone.fromJson({
      'phone': '992900000000',
      'reason': 1,
      'students': [
        {'studentId': 7, 'studentName': 'Рахимов Фируз'},
      ],
    });
    expect(phone.reason, SuspiciousPhoneReason.sharedStudentPhone);
    expect(phone.students.single.studentId, 7);
    expect(SuspiciousPhone.fromJson({'reason': 9}).reason, isNull);
  });

  test('a charge anomaly: the kind and the amounts', () {
    final anomaly = ChargeAnomaly.fromJson({'kind': 0, 'cycleAmount': 300});
    expect(anomaly.kind, ChargeAnomalyKind.duplicateCharge);
    expect(anomaly.cycleAmount, 300);
    expect(anomaly.chargedAmount, isNull);
    expect(ChargeAnomaly.fromJson({'kind': 9}).kind, isNull);
  });

  test('an expense: its category and the missing receipt', () {
    final expense = CashExpense.fromJson({
      'transactionId': 5,
      'amount': 300,
      'category': 1,
      'description': 'Маркеры',
      'receiptPrinted': false,
    });
    expect(expense.category, isNotNull);
    expect(expense.amount, 300);
    expect(expense.receiptPrinted, isFalse);
  });

  group('the requests', () {
    late FakeHttpAdapter adapter;

    Map<String, dynamic> query() =>
        Map<String, dynamic>.from(adapter.requests.single.queryParameters);

    test('SMS problems: a page of the period and the branch', () async {
      adapter = FakeHttpAdapter.json(
        page([
          {'smsLogId': 3, 'status': 2},
        ]),
      );
      final result = await CashControlIssuesRepository(fakeDio(adapter))
          .smsProblems(
            from: from,
            to: to,
            pageNumber: 2,
            pageSize: 20,
            centerId: 4,
          );

      expect(result.data.single.reason, SmsProblemReason.noBalance);
      expect(adapter.requests.single.path, '/CashControl/sms-problems');
      expect(query(), {
        'pageNumber': 2,
        'pageSize': 20,
        'from': '2026-12-02',
        'to': '2026-12-31',
        'centerId': 4,
      });
    });

    test(
      'expenses: the cashier goes into the page and into the file',
      () async {
        adapter = FakeHttpAdapter.json(page([]));
        final repository = CashControlIssuesRepository(fakeDio(adapter));
        await repository.expenses(
          from: from,
          to: to,
          pageNumber: 1,
          pageSize: 20,
          cashierId: 9,
        );
        final asked = query();
        adapter.requests.clear();

        await repository.exportExpenses(from: from, to: to, cashierId: 9);

        final request = adapter.requests.single;
        expect(request.method, 'POST');
        expect(request.path, '/Export/cash-control/expenses');
        final body = Map<String, dynamic>.from(request.data as Map);
        expect(body['columns'], isEmpty);
        expect(body['filter'], {
          'from': '2026-12-02',
          'to': '2026-12-31',
          'cashierId': 9,
        });
        expect(asked['cashierId'], 9);
      },
    );

    test('the lists without pages read a plain list', () async {
      adapter = FakeHttpAdapter.json({
        'data': [
          {'phone': '992900000000', 'reason': 0},
        ],
      });
      final phones = await CashControlIssuesRepository(fakeDio(adapter))
          .suspiciousPhones(from: from, to: to);

      expect(phones.single.reason, SuspiciousPhoneReason.employeePhone);
      expect(adapter.requests.single.path, '/CashControl/suspicious-phones');
      expect(query().containsKey('pageNumber'), isFalse);
    });

    test('the other three files go to their own paths', () async {
      adapter = FakeHttpAdapter.json({});
      final repository = CashControlIssuesRepository(fakeDio(adapter));
      await repository.exportSmsProblems(from: from, to: to);
      await repository.exportChargeAnomalies(from: from, to: to);
      await repository.exportAttendingNotPaying(from: from, to: to);

      expect(
        [for (final r in adapter.requests) r.path],
        [
          '/Export/cash-control/sms-problems',
          '/Export/cash-control/charge-anomalies',
          '/Export/cash-control/attending-not-paying',
        ],
      );
    });
  });
}
