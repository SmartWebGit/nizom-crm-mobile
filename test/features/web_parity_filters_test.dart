import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/candidates/data/candidates_repository.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate_search.dart';
import 'package:nizom_crm_mobile/features/finance/data/cash_control_repository.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/sms/data/sms_repository.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/students/data/students_repository.dart';
import 'package:nizom_crm_mobile/features/students/domain/students_filter.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/students_filter_provider.dart';

import '../support/fake_http_adapter.dart';

/// The filters the web has and the phone got after the web-parity pass (`docs/web-parity.md`):
/// each reaches the server under the name of `nizom-docs/api`.
void main() {
  group('custom period of the money screens', () {
    test('keeps its days, both ends included', () {
      final period = FinancePeriod.custom(
        from: DateTime(2026, 11, 3, 15),
        to: DateTime(2026, 11, 20, 8),
      );
      expect(period.isCustom, isTrue);
      final range = period.range(DateTime(2030));
      expect(range.from, DateTime(2026, 11, 3));
      expect(range.to, DateTime(2026, 11, 20));
    });

    test('an end before the start swaps the days', () {
      final period = FinancePeriod.custom(
        from: DateTime(2026, 11, 20),
        to: DateTime(2026, 11, 3),
      );
      expect(period.range().from, DateTime(2026, 11, 3));
      expect(period.range().to, DateTime(2026, 11, 20));
    });

    test('counts its days, both ends included', () {
      expect(
        FinancePeriod.custom(
          from: DateTime(2026, 11, 3),
          to: DateTime(2026, 11, 3),
        ).days(),
        1,
      );
      expect(
        FinancePeriod.custom(
          from: DateTime(2026),
          to: DateTime(2026, 12, 31),
        ).days(),
        365,
      );
      expect(FinancePeriod.thisMonth.days(DateTime(2026, 2, 10)), 10);
      expect(FinancePeriod.lastMonth.days(DateTime(2026, 3, 10)), 28);
    });

    test('equal days are one period, a quick pick is not custom', () {
      expect(
        FinancePeriod.custom(
          from: DateTime(2026, 11),
          to: DateTime(2026, 11, 2),
        ),
        FinancePeriod.custom(
          from: DateTime(2026, 11),
          to: DateTime(2026, 11, 2),
        ),
      );
      expect(FinancePeriod.thisMonth.isCustom, isFalse);
      expect(FinancePeriod.thisMonth, FinancePeriod.thisMonth);
      expect(FinancePeriod.thisMonth, isNot(FinancePeriod.lastMonth));
    });
  });

  test('cash control: how it was paid and what the correction is', () async {
    final adapter = FakeHttpAdapter.json({'data': <Object>[]});
    final repository = CashControlRepository(fakeDio(adapter));
    for (final method in CashMethodFilter.values) {
      await repository.operations(
        from: DateTime(2026, 11),
        to: DateTime(2026, 11, 30),
        pageNumber: 1,
        pageSize: 20,
        method: method,
      );
    }
    await repository.operations(
      from: DateTime(2026, 11),
      to: DateTime(2026, 11, 30),
      pageNumber: 1,
      pageSize: 20,
    );
    final queries = [for (final r in adapter.requests) r.queryParameters];
    expect(queries[0]['method'], 0);
    expect(queries[1]['method'], 1);
    expect(queries[2]['method'], 3);
    expect(queries[3]['unknownMethod'], true);
    expect(queries[3].containsKey('method'), isFalse);
    expect(queries[4].containsKey('method'), isFalse);
    expect(queries[4].containsKey('unknownMethod'), isFalse);

    adapter.requests.clear();
    await repository.corrections(
      from: DateTime(2026, 11),
      to: DateTime(2026, 11, 30),
      pageNumber: 1,
      pageSize: 20,
      kind: CashCorrectionKind.discount,
    );
    await repository.corrections(
      from: DateTime(2026, 11),
      to: DateTime(2026, 11, 30),
      pageNumber: 1,
      pageSize: 20,
    );
    expect(adapter.requests[0].queryParameters['kind'], 3);
    expect(adapter.requests[1].queryParameters.containsKey('kind'), isFalse);
  });

  test('sms campaigns: status and source by their numbers', () async {
    final adapter = FakeHttpAdapter.json({'data': <Object>[]});
    final repository = SmsRepository(fakeDio(adapter));
    await repository.campaigns(
      pageNumber: 1,
      pageSize: 20,
      status: SmsCampaignStatus.scheduled,
      source: SmsSource.bulk,
    );
    await repository.campaigns(pageNumber: 1, pageSize: 20);
    expect(adapter.requests[0].queryParameters['status'], 4);
    expect(adapter.requests[0].queryParameters['source'], 2);
    expect(adapter.requests[1].queryParameters.containsKey('status'), isFalse);
    expect(adapter.requests[1].queryParameters.containsKey('source'), isFalse);
  });

  group('candidates search', () {
    test('a name goes as the name', () {
      final search = CandidateSearch.parse('  Зарина ');
      expect(search.fullName, 'Зарина');
      expect(search.phoneNumber, isNull);
    });

    test('digits go as a phone, without spaces and brackets', () {
      final search = CandidateSearch.parse('+992 (90) 000-22');
      expect(search.phoneNumber, '+9929000022');
      expect(search.fullName, isNull);
    });

    test('one or two digits are still a name; empty asks for all', () {
      expect(CandidateSearch.parse('77').fullName, '77');
      final empty = CandidateSearch.parse('   ');
      expect(empty.fullName, isNull);
      expect(empty.phoneNumber, isNull);
    });

    test('a plus only at the start belongs to a phone', () {
      expect(CandidateSearch.parse('+992900').phoneNumber, '+992900');
      final odd = CandidateSearch.parse('99+2');
      expect(odd.phoneNumber, isNull);
      expect(odd.fullName, '99+2');
    });

    test('a name with digits is a name', () {
      expect(CandidateSearch.parse('Али 2').fullName, 'Али 2');
    });

    test('the list asks the server for the phone', () async {
      final adapter = FakeHttpAdapter.json({'data': <Object>[]});
      final repository = CandidatesRepository(fakeDio(adapter));
      await repository.page(pageNumber: 1, pageSize: 20, search: '900001');
      await repository.page(pageNumber: 1, pageSize: 20, search: 'Фарход');
      expect(adapter.requests[0].queryParameters['phoneNumber'], '900001');
      expect(
        adapter.requests[0].queryParameters.containsKey('fullName'),
        isFalse,
      );
      expect(adapter.requests[1].queryParameters['fullName'], 'Фарход');
      expect(
        adapter.requests[1].queryParameters.containsKey('phoneNumber'),
        isFalse,
      );
    });
  });

  test('students: age bracket as minAge and maxAge', () async {
    final adapter = FakeHttpAdapter.json({'data': <Object>[]});
    final repository = StudentsRepository(fakeDio(adapter));
    for (final age in [...StudentAgeRange.values, null]) {
      await repository.getPage(
        pageNumber: 1,
        pageSize: 20,
        filter: StudentsFilter(age: age),
      );
    }
    final queries = [for (final r in adapter.requests) r.queryParameters];
    expect(queries[0]['maxAge'], 11);
    expect(queries[0].containsKey('minAge'), isFalse);
    expect([queries[1]['minAge'], queries[1]['maxAge']], [12, 17]);
    expect([queries[2]['minAge'], queries[2]['maxAge']], [18, 24]);
    expect(queries[3]['minAge'], 25);
    expect(queries[3].containsKey('maxAge'), isFalse);
    expect(queries[4].containsKey('minAge'), isFalse);
    expect(queries[4].containsKey('maxAge'), isFalse);
    expect(const StudentsFilter(age: StudentAgeRange.teen).isSet, isTrue);
  });

  test('students: a year of birth as its first and last day', () async {
    final adapter = FakeHttpAdapter.json({'data': <Object>[]});
    await StudentsRepository(fakeDio(adapter)).getPage(
      pageNumber: 1,
      pageSize: 20,
      filter: const StudentsFilter(birthYear: 2012),
    );
    final query = adapter.requests.single.queryParameters;
    expect(query['birthdayFrom'], '2012-01-01');
    expect(query['birthdayTo'], '2012-12-31');
  });

  test('students: the year of birth is set, cleared and reset on its own', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(studentsFilterProvider, (_, _) {});
    final controller = container.read(studentsFilterProvider.notifier);
    StudentsFilter filter() => container.read(studentsFilterProvider);

    controller
      ..setAge(StudentAgeRange.teen)
      ..setBirthYear(2012);
    expect(filter().birthYear, 2012);
    expect(filter().age, StudentAgeRange.teen);
    controller
      ..setAge(null)
      ..setBirthYear(2013);
    expect(filter().birthYear, 2013);
    expect(filter().isSet, isTrue);
    controller.reset();
    expect(filter().isSet, isFalse);
  });
}
