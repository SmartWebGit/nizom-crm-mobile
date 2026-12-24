import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/knowledge_level.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status.dart';
import 'package:nizom_crm_mobile/core/enums/preferred_time.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/candidates/data/candidates_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cohorts_repository.dart';
import 'package:nizom_crm_mobile/features/courses/data/courses_repository.dart';
import 'package:nizom_crm_mobile/features/employees/data/employees_repository.dart';
import 'package:nizom_crm_mobile/features/finance/data/cash_control_repository.dart';
import 'package:nizom_crm_mobile/features/finance/data/debt_write_offs_repository.dart';
import 'package:nizom_crm_mobile/features/finance/data/finance_repository.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_filter_options.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/groups/data/groups_repository.dart';
import 'package:nizom_crm_mobile/features/mentors/data/mentors_repository.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/domain/salary_row_filter.dart';
import 'package:nizom_crm_mobile/features/students/data/students_repository.dart';
import 'package:nizom_crm_mobile/features/students/domain/students_filter.dart';

import '../support/fake_http_adapter.dart';

/// The web's filters of each list reach the server under the names of `nizom-docs/api`.
void main() {
  test('students: status, payment, group, course and gender', () async {
    final adapter = FakeHttpAdapter.json({'data': <Object>[]});
    await StudentsRepository(fakeDio(adapter)).getPage(
      pageNumber: 1,
      pageSize: 20,
      filter: const StudentsFilter(
        status: GroupStatus.inactive,
        payment: PaymentStatus.pending,
        groupId: 12,
        courseId: 9,
        gender: Gender.female,
      ),
    );
    expect(adapter.requests.single.queryParameters, {
      'pageNumber': 1,
      'pageSize': 20,
      'active': 1,
      'paymentStatus': 2,
      'groupId': 12,
      'courseId': 9,
      'gender': 1,
    });
  });

  test('mentors: gender', () async {
    final adapter = FakeHttpAdapter.json({'data': <Object>[]});
    await MentorsRepository(fakeDio(adapter))
        .getPage(pageNumber: 1, pageSize: 20, gender: Gender.male);
    expect(adapter.requests.single.queryParameters['gender'], 0);
  });

  test('employees: role by its server number, status and gender', () async {
    final adapter = FakeHttpAdapter.json({'data': <Object>[]});
    await EmployeesRepository(fakeDio(adapter)).getPage(
      pageNumber: 1,
      pageSize: 20,
      role: Role.manager,
      status: GroupStatus.active,
      gender: Gender.female,
    );
    final query = adapter.requests.single.queryParameters;
    expect(query['role'], 1);
    expect(query['activeStatus'], 0);
    expect(query['gender'], 1);
  });

  test('candidates: course, preferred time and level', () async {
    final adapter = FakeHttpAdapter.json({'data': <Object>[]});
    await CandidatesRepository(fakeDio(adapter)).page(
      pageNumber: 1,
      pageSize: 12,
      courseId: 9,
      preferredTime: PreferredTime.evening,
      knowledgeLevel: KnowledgeLevel.advanced,
    );
    final query = adapter.requests.single.queryParameters;
    expect(query['courseId'], 9);
    expect(query['preferredTime'], PreferredTime.evening.value);
    expect(query['knowledgeLevel'], KnowledgeLevel.advanced.value);
  });

  test('forgiven debts: group', () async {
    final adapter = FakeHttpAdapter.json({'data': <Object>[]});
    await DebtWriteOffsRepository(fakeDio(adapter))
        .page(pageNumber: 1, pageSize: 20, groupId: 46);
    expect(adapter.requests.single.queryParameters['groupId'], 46);
  });

  test(
    'cash control: the cashier narrows operations and corrections',
    () async {
      final adapter = FakeHttpAdapter.json({'data': <Object>[]});
      final repository = CashControlRepository(fakeDio(adapter));
      final from = DateTime(2026, 12);
      final to = DateTime(2026, 12, 17);
      await repository.operations(
        from: from,
        to: to,
        pageNumber: 1,
        pageSize: 20,
        cashierId: 2,
      );
      await repository.corrections(
        from: from,
        to: to,
        pageNumber: 1,
        pageSize: 20,
        cashierId: 2,
      );
      expect(
        [for (final r in adapter.requests) r.queryParameters['cashierId']],
        [2, 2],
      );
    },
  );

  test('group choices of any status leave the status out', () async {
    final adapter = FakeHttpAdapter.json({'data': <Object>[]});
    final repository = GroupsRepository(fakeDio(adapter));
    await repository.getOptions();
    await repository.getOptions(anyStatus: true);
    expect(adapter.requests[0].queryParameters['Status'], 0);
    expect(adapter.requests[1].queryParameters.containsKey('Status'), isFalse);
  });

  test('the short lists ask for a whole page: without a size the server '
      'stops at ten', () async {
    final adapter = FakeHttpAdapter.json({'data': <Object>[]});
    await CoursesRepository(fakeDio(adapter)).simple();
    await CohortsRepository(fakeDio(adapter)).getOptions(centerId: 4);
    expect(adapter.requests[0].path, '/Course/simple');
    expect(adapter.requests[0].queryParameters, {
      'pageNumber': 1,
      'pageSize': 200,
    });
    expect(adapter.requests[1].path, '/ClusterGroup/simple');
    expect(adapter.requests[1].queryParameters, {
      'pageNumber': 1,
      'pageSize': 200,
      'centerId': 4,
    });
  });

  test('a new period clears the cashier of the cash control', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(cashControlCashierProvider, (_, _) {});
    container.read(cashControlCashierProvider.notifier).set(2);
    expect(container.read(cashControlCashierProvider), 2);
    container
        .read(cashControlPeriodProvider.notifier)
        .set(FinancePeriod.lastMonth);
    expect(container.read(cashControlCashierProvider), isNull);
  });

  test('income: cashier, kind and category, and the chips\' choices', () async {
    final adapter = FakeHttpAdapter.json({
      'data': {
        'transactions': {'data': <Object>[]},
        'filterOptions': {
          'cashiers': [
            {'id': 21, 'name': 'Фарид Каримов'},
          ],
          'kinds': [
            {'key': 'TopUp', 'label': 'Пополнение'},
            {'key': '', 'label': 'пусто'},
          ],
          'categories': [
            {'category': 2, 'label': 'Гранты'},
            {'category': 9999, 'label': 'неизвестно'},
          ],
        },
      },
    });
    final report = await FinanceRepository(fakeDio(adapter)).report(
      type: CashFlowType.income,
      from: DateTime(2026, 12),
      to: DateTime(2026, 12, 31),
      pageNumber: 1,
      pageSize: 20,
      cashierId: 21,
      kind: 'TopUp',
      category: TransactionCategory.fromValue(2),
    );
    final query = adapter.requests.single.queryParameters;
    expect(query['performedByUserId'], 21);
    expect(query['typeKey'], 'TopUp');
    expect(query['category'], 2);
    expect(report.options.cashiers.single.name, 'Фарид Каримов');
    expect([for (final k in report.options.kinds) k.key], ['TopUp']);
    expect(report.options.categories, [TransactionCategory.fromValue(2)]);
  });

  test('no filterOptions in the answer: no choices', () {
    final options = CashFlowFilterOptions.fromJson(const {});
    expect(options.cashiers, isEmpty);
    expect(options.kinds, isEmpty);
    expect(options.categories, isEmpty);
  });

  group('salary month people', () {
    PayrollCloseRow row(String name, int level, int? status) =>
        PayrollCloseRow.fromJson({
          'fullName': name,
          'level': level,
          'status': status,
          'recordId': status == null ? null : 1,
        });
    final rows = [
      row('Рустам Назаров', 0, 3),
      row('Шахноза Ибодова', 2, null),
      row('Фарид Каримов', 1, 0),
    ];

    test('search is any part of the name, any case', () {
      final found = filterSalaryRows(rows, search: 'наз');
      expect([for (final r in found) r.fullName], ['Рустам Назаров']);
    });

    test('a draft counts as not calculated, as on the web', () {
      final found = filterSalaryRows(
        rows,
        status: SalaryRowStatus.notCalculated,
      );
      expect(found.length, 2);
    });

    test('level and status together', () {
      expect(
        filterSalaryRows(
          rows,
          level: PayrollCloseLevel.blocked,
          status: SalaryRowStatus.notCalculated,
        ).single.fullName,
        'Шахноза Ибодова',
      );
      expect(
        filterSalaryRows(rows, level: PayrollCloseLevel.ready).single.fullName,
        'Рустам Назаров',
      );
    });
  });
}
