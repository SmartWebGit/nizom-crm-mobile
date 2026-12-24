import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/candidates/data/candidates_repository.dart';
import 'package:nizom_crm_mobile/features/complaints/data/complaints_repository.dart';
import 'package:nizom_crm_mobile/features/complaints/domain/complaint_filter.dart';
import 'package:nizom_crm_mobile/features/employees/data/employees_repository.dart';
import 'package:nizom_crm_mobile/features/finance/data/cash_control_repository.dart';
import 'package:nizom_crm_mobile/features/finance/data/debt_write_offs_repository.dart';
import 'package:nizom_crm_mobile/features/finance/data/finance_repository.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_filter.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_flow_providers.dart';
import 'package:nizom_crm_mobile/features/mentors/data/mentors_repository.dart';
import 'package:nizom_crm_mobile/features/salary/data/salary_repository.dart';
import 'package:nizom_crm_mobile/features/students/data/students_repository.dart';
import 'package:nizom_crm_mobile/features/students/domain/students_filter.dart';
import 'package:nizom_crm_mobile/features/timesheet/data/timesheet_repository.dart';

import '../support/fake_http_adapter.dart';

/// "Excel" on the lists (`nizom-docs/api/export.md`): each file is asked with the filter the list
/// has on screen and with the server's default columns, and the request is a `POST`.
void main() {
  late FakeHttpAdapter adapter;

  setUp(() => adapter = FakeHttpAdapter.json({}));

  Map<String, dynamic> body() =>
      Map<String, dynamic>.from(adapter.requests.single.data as Map);

  Map<String, dynamic> filter() => Map<String, dynamic>.from(body()['filter']);

  void expectPost(String path) {
    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, path);
    expect(body()['columns'], isEmpty);
  }

  test('students: the search and the chips of the list, no page', () async {
    await StudentsRepository(fakeDio(adapter)).exportStudents(
      search: 'ova',
      centerId: 2,
      filter: const StudentsFilter(
        status: GroupStatus.active,
        gender: Gender.female,
        groupId: 12,
        age: StudentAgeRange.teen,
        birthYear: 2012,
      ),
    );

    expectPost('/Export/students');
    expect(filter(), {
      'search': 'ova',
      'centerId': 2,
      'active': GroupStatus.active.value,
      'groupId': 12,
      'gender': Gender.female.value,
      'minAge': 12,
      'maxAge': 17,
      'birthdayFrom': '2012-01-01',
      'birthdayTo': '2012-12-31',
    });
  });

  test('students: no chips, an empty filter', () async {
    await StudentsRepository(fakeDio(adapter)).exportStudents();

    expectPost('/Export/students');
    expect(filter(), isEmpty);
  });

  test('employees: role, status and gender as in the list', () async {
    await EmployeesRepository(fakeDio(adapter)).exportEmployees(
      search: 'ali',
      role: Role.manager,
      status: GroupStatus.inactive,
      gender: Gender.male,
    );

    expectPost('/Export/employees');
    expect(filter()['search'], 'ali');
    expect(filter()['role'], isNotNull);
    expect(filter()['activeStatus'], GroupStatus.inactive.value);
    expect(filter()['gender'], Gender.male.value);
  });

  test('teachers: the search and the gender chip', () async {
    await MentorsRepository(fakeDio(adapter))
        .exportMentors(search: 'sa', centerId: 4, gender: Gender.female);

    expectPost('/Export/mentors');
    expect(filter(), {'search': 'sa', 'centerId': 4, 'gender': 1});
  });

  test('applications: digits go as a phone, the status chip stays', () async {
    await CandidatesRepository(fakeDio(adapter)).exportCandidates(
      status: CandidateStatus.fresh,
      search: '+992 900 11 22 33',
    );

    expectPost('/Export/candidates');
    expect(filter()['status'], CandidateStatus.fresh.value);
    expect(filter()['phoneNumber'], isNotNull);
    expect(filter().containsKey('fullName'), isFalse);
  });

  test('income: the period, the chips, several values as arrays', () async {
    await FinanceRepository(fakeDio(adapter)).exportReport(
      type: CashFlowType.income,
      from: DateTime(2026, 11),
      to: DateTime(2026, 11, 30),
      search: 'ali',
      methods: const [PaymentMethod.card, PaymentMethod.mobile],
      cashierId: 7,
      kind: 'TopUp',
    );

    expectPost('/Export/cash-flow');
    expect(filter(), {
      'type': 1,
      'from': '2026-11-01',
      'to': '2026-11-30',
      'search': 'ali',
      'paymentMethod': [1, 3],
      'performedByUserId': 7,
      'typeKey': ['TopUp'],
    });
  });

  test('expenses: the cash-only chip and the unknown way', () async {
    await FinanceRepository(fakeDio(adapter)).exportReport(
      type: CashFlowType.expense,
      from: DateTime(2026, 11),
      to: DateTime(2026, 11, 30),
      unknownMethod: true,
    );

    expect(filter()['type'], 2);
    expect(filter()['unknownPaymentMethod'], isTrue);
    expect(filter().containsKey('paymentMethod'), isFalse);
  });

  test('forgiven debts: the period and the group, a day format', () async {
    await DebtWriteOffsRepository(
      fakeDio(adapter),
    ).export(from: DateTime(2026, 10), to: DateTime(2026, 10, 31), groupId: 5);

    expectPost('/Export/debt-write-offs');
    expect(filter(), {'from': '2026-10-01', 'to': '2026-10-31', 'groupId': 5});
  });

  test('forgiven debts: no period is no border', () async {
    await DebtWriteOffsRepository(fakeDio(adapter)).export();

    expect(filter(), isEmpty);
  });

  test('salary: the month, the search and the branch', () async {
    await SalaryRepository(fakeDio(adapter))
        .exportMonth(month: 3, year: 2026, search: 'ali', centerId: 2);

    expectPost('/Export/payroll');
    expect(filter(), {
      'month': 3,
      'year': 2026,
      'search': 'ali',
      'centerId': 2,
    });
  });

  test('timesheet: the month and the branch, no columns', () async {
    await TimesheetRepository(fakeDio(adapter))
        .exportMonth(year: 2026, month: 11, centerId: 2);

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/Export/timesheet');
    expect(filter(), {'year': 2026, 'month': 11, 'centerId': 2});
    expect(body().containsKey('columns'), isFalse);
  });

  test('cash control, operations: the period, cashier and chips', () async {
    await CashControlRepository(fakeDio(adapter)).exportOperations(
      from: DateTime(2026, 11),
      to: DateTime(2026, 11, 30),
      withoutReceipt: true,
      method: CashMethodFilter.card,
      cashierId: 9,
    );

    expectPost('/Export/cash-control/operations');
    expect(filter(), {
      'from': '2026-11-01',
      'to': '2026-11-30',
      'withoutReceipt': true,
      'method': 1,
      'cashierId': 9,
    });
  });

  test('cash control, corrections: the kind of the chip', () async {
    await CashControlRepository(fakeDio(adapter)).exportCorrections(
      from: DateTime(2026, 11),
      to: DateTime(2026, 11, 30),
      kind: CashCorrectionKind.discount,
    );

    expectPost('/Export/cash-control/corrections');
    expect(filter()['kind'], 3);
  });

  test('complaints: the status of the view and the branch', () async {
    await ComplaintsRepository(fakeDio(adapter))
        .export(filter: ComplaintFilter.resolved, centerId: 3);

    expectPost('/Export/cash-control/complaints');
    expect(filter(), {'status': 1, 'centerId': 3});
  });

  test('complaints: all of them is no status', () async {
    await ComplaintsRepository(fakeDio(adapter)).export();

    expect(filter(), isEmpty);
  });

  group('the list and its file ask the server for the same rows', () {
    Map<String, dynamic> getQuery(FakeHttpAdapter a) {
      final query = Map<String, dynamic>.from(a.requests.single.queryParameters)
        ..remove('pageNumber')
        ..remove('pageSize');
      return query;
    }

    final from = DateTime(2026, 11);
    final to = DateTime(2026, 11, 30);

    test('income', () async {
      final list = FakeHttpAdapter.json({'data': <Object>[]});
      try {
        await FinanceRepository(fakeDio(list)).report(
          type: CashFlowType.income,
          from: from,
          to: to,
          pageNumber: 1,
          pageSize: 20,
          search: 'ali',
          methods: const [PaymentMethod.cash],
          cashierId: 7,
          kind: 'TopUp',
          category: TransactionCategory.grant,
        );
      } on Object {
        // The answer is empty: only the request matters here.
      }
      await FinanceRepository(fakeDio(adapter)).exportReport(
        type: CashFlowType.income,
        from: from,
        to: to,
        search: 'ali',
        methods: const [PaymentMethod.cash],
        cashierId: 7,
        kind: 'TopUp',
        category: TransactionCategory.grant,
      );

      final query = getQuery(list);
      // The query takes one kind and one category, the body takes arrays.
      expect(query.remove('typeKey'), 'TopUp');
      expect(query.remove('category'), TransactionCategory.grant.value);
      final sent = filter()
        ..remove('typeKey')
        ..remove('category');
      expect(sent, query);
      expect(filter()['typeKey'], ['TopUp']);
      expect(filter()['category'], [TransactionCategory.grant.value]);
    });

    test('forgiven debts', () async {
      final list = FakeHttpAdapter.json({'data': <Object>[]});
      try {
        await DebtWriteOffsRepository(fakeDio(list)).page(
          pageNumber: 1,
          pageSize: 20,
          from: from,
          to: to,
          studentId: 4,
          groupId: 5,
          centerId: 2,
        );
      } on Object {
        // Only the request matters here.
      }
      await DebtWriteOffsRepository(fakeDio(adapter))
          .export(from: from, to: to, studentId: 4, groupId: 5, centerId: 2);

      expect(filter(), getQuery(list));
    });

    test('cash control operations and corrections', () async {
      final operations = FakeHttpAdapter.json({'data': <Object>[]});
      final corrections = FakeHttpAdapter.json({'data': <Object>[]});
      try {
        await CashControlRepository(fakeDio(operations)).operations(
          from: from,
          to: to,
          pageNumber: 1,
          pageSize: 20,
          withoutReceipt: true,
          method: CashMethodFilter.unknown,
          cashierId: 9,
          centerId: 2,
        );
      } on Object {
        // Only the request matters here.
      }
      try {
        await CashControlRepository(fakeDio(corrections)).corrections(
          from: from,
          to: to,
          pageNumber: 1,
          pageSize: 20,
          kind: CashCorrectionKind.withdraw,
          cashierId: 9,
          centerId: 2,
        );
      } on Object {
        // Only the request matters here.
      }
      final exportOperations = FakeHttpAdapter.json({});
      final exportCorrections = FakeHttpAdapter.json({});
      final repository = CashControlRepository(fakeDio(exportOperations));
      await repository.exportOperations(
        from: from,
        to: to,
        withoutReceipt: true,
        method: CashMethodFilter.unknown,
        cashierId: 9,
        centerId: 2,
      );
      await CashControlRepository(fakeDio(exportCorrections)).exportCorrections(
        from: from,
        to: to,
        kind: CashCorrectionKind.withdraw,
        cashierId: 9,
        centerId: 2,
      );

      Map<String, dynamic> sent(FakeHttpAdapter a) => Map<String, dynamic>.from(
        (a.requests.single.data as Map)['filter'] as Map,
      );
      expect(sent(exportOperations), getQuery(operations));
      expect(sent(exportCorrections), getQuery(corrections));
    });
  });

  group('the buttons ask for what the chips of the screen show', () {
    ProviderContainer containerFor(FakeHttpAdapter a) {
      final dio = fakeDio(a);
      final container = ProviderContainer(
        overrides: [
          currentRoleProvider.overrideWithValue(Role.manager),
          financeRepositoryProvider.overrideWithValue(FinanceRepository(dio)),
          cashControlRepositoryProvider.overrideWithValue(
            CashControlRepository(dio),
          ),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('expenses: the period, search and method set on the screen', () async {
      final container = containerFor(adapter);
      container.listen(cashFlowFilterProvider(CashFlowType.expense), (_, _) {});
      container.read(cashFlowFilterProvider(CashFlowType.expense).notifier)
        ..setPeriod(FinancePeriod.lastMonth)
        ..setSearch(' rent ')
        ..setMethod(CashFlowMethodFilter.cash);

      await container.read(exportCashFlowProvider(CashFlowType.expense))();

      final range = FinancePeriod.lastMonth.range();
      expectPost('/Export/cash-flow');
      expect(filter(), {
        'type': 2,
        'from': formatApiDate(range.from),
        'to': formatApiDate(range.to),
        'search': 'rent',
        'paymentMethod': [0],
      });
    });

    test(
      'cash control: the operations chips, not the corrections one',
      () async {
        final container = containerFor(adapter);
        container
          ..listen(cashWithoutReceiptProvider, (_, _) {})
          ..listen(cashMethodProvider, (_, _) {})
          ..listen(cashKindProvider, (_, _) {})
          ..read(cashWithoutReceiptProvider.notifier).set(true)
          ..read(cashMethodProvider.notifier).set(CashMethodFilter.online)
          ..read(cashKindProvider.notifier).set(CashCorrectionKind.discount);

        await container.read(exportCashOperationsProvider)();

        expectPost('/Export/cash-control/operations');
        expect(filter()['withoutReceipt'], isTrue);
        expect(filter()['method'], 3);
        expect(filter().containsKey('kind'), isFalse);
      },
    );
  });
}
