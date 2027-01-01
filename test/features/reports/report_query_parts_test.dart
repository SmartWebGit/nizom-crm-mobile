import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/reports/domain/analytics_group.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_analytics.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_period_preset.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_run.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_section.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_sort.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_template.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/cash_flow_columns.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/report_filter_text.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import 'reports_fixtures.dart';

final _l10n = AppLocalizationsRu();

final List<ReportDef> _reports = ReportDef.listFromJson(
  catalogBody['data']! as Map<String, dynamic>,
);
final ReportDef _payments = _reports.first;
final ReportDef _debts = _reports.last;

void main() {
  group('columns and order', () {
    test('a grouping has columns of its own', () {
      expect(_payments.columnsFor(null).map((c) => c.key), [
        'student',
        'amount',
        'paidAt',
        'comment',
      ]);
      expect(_payments.columnsFor('byDay').map((c) => c.key), ['day']);
      expect(_payments.columnsFor('gone'), isEmpty);
      expect(
        _payments.defaultSort,
        const ReportSort('paidAt', descending: true),
      );
    });

    test('they go with the request and leave with another grouping', () {
      const query = ReportQuery(
        columns: ['student', 'paidAt'],
        sort: ReportSort('amount', descending: true),
      );
      final body = query.toRequest();
      expect(body['columns'], ['student', 'paidAt']);
      expect(body['sort'], {'key': 'amount', 'direction': 'desc'});
      expect(ReportQuery.fromRequest({...body}), query);

      final grouped = query.withGroupBy('byDay');
      expect(grouped.columns, isNull);
      expect(grouped.sort, isNull);
    });
  });

  group('filters', () {
    test('a changed filter takes the ones that depend on it along', () {
      final filters = {'courseId': 3, 'groupId': 7, 'method': 'cash'};
      expect(_payments.changeFilter(filters, 'courseId', 4), {
        'method': 'cash',
        'courseId': 4,
      });
      expect(_payments.changeFilter(filters, 'method', null), {
        'courseId': 3,
        'groupId': 7,
      });
    });

    test('the search is apart from the others and survives a reset', () {
      expect(_debts.search!.title, 'Имя или телефон');
      expect(_payments.search, isNull);
      expect(_debts.onlySearch({'search': 'Али', 'onlyActive': true}), {
        'search': 'Али',
      });
    });

    test('a filter that is on, in words', () {
      const range = ReportFilterSpec(
        key: 'born',
        title: 'Родился',
        type: ReportFilterType.dateRange,
      );
      const sums = ReportFilterSpec(
        key: 'sum',
        title: 'Сумма',
        type: ReportFilterType.numberRange,
      );
      final method = _payments.filter('method')!;
      final active = _debts.filter('onlyActive')!;

      expect(reportFilterText(_l10n, active, true), _l10n.reportsYes);
      expect(reportFilterText(_l10n, active, false), _l10n.reportsNo);
      expect(
        reportFilterText(_l10n, range, {'from': '2026-12-01', 'to': null}),
        '01.12.2026 — …',
      );
      expect(reportFilterText(_l10n, sums, {'min': null, 'max': 50}), '… — 50');
      expect(
        reportFilterText(_l10n, method, [
          'cash',
          'card',
        ], options: method.options),
        'Наличные, Карта',
      );
      // While the options load only the name of the filter can be shown.
      expect(reportFilterText(_l10n, method, ['cash']), isNull);
    });
  });

  group('a period by its name', () {
    // A Wednesday.
    final now = DateTime(2026, 12, 23, 15);

    test('is counted from today', () {
      expect(ReportPeriodPreset.yesterday.days(now), (
        from: DateTime(2026, 12, 22),
        to: DateTime(2026, 12, 22),
      ));
      expect(ReportPeriodPreset.thisWeek.days(now), (
        from: DateTime(2026, 12, 21),
        to: DateTime(2026, 12, 23),
      ));
      expect(ReportPeriodPreset.thisMonth.days(now), (
        from: DateTime(2026, 12),
        to: DateTime(2026, 12, 23),
      ));
      expect(ReportPeriodPreset.lastMonth.days(DateTime(2026, 3, 31)), (
        from: DateTime(2026, 2),
        to: DateTime(2026, 2, 28),
      ));
    });

    test('takes the form the report asks for', () {
      const preset = ReportPeriodPreset.lastMonth;
      ReportQuery of(ReportPeriodType type) =>
          preset.applyTo(const ReportQuery(groupBy: 'x'), type, now);

      expect(
        of(ReportPeriodType.month),
        ReportQuery(month: DateTime(2026, 11), groupBy: 'x'),
      );
      expect(
        of(ReportPeriodType.months),
        ReportQuery(
          fromMonth: DateTime(2026, 11),
          toMonth: DateTime(2026, 11),
          groupBy: 'x',
        ),
      );
      expect(of(ReportPeriodType.none), const ReportQuery(groupBy: 'x'));
    });
  });

  test('a template gives the request of today', () {
    final templates = [
      for (final item in templatesBody['data']! as List)
        ReportTemplate.fromJson(item as Map<String, dynamic>),
    ];
    final now = DateTime(2026, 12, 23);

    expect(
      templates.first.queryFor(ReportPeriodType.range, now),
      ReportQuery(
        from: DateTime(2026, 11),
        to: DateTime(2026, 11, 30),
        filters: const {
          'method': ['cash'],
        },
        columns: const ['student', 'paidAt'],
        sort: const ReportSort('amount', descending: true),
      ),
    );
    // Without a period of its own the report takes its default one.
    expect(
      templates.last.queryFor(ReportPeriodType.range, now),
      const ReportQuery(groupBy: 'byDay'),
    );
  });

  test('the catalog by section, in the order of the server', () {
    final sections = ReportSection.of(_reports);
    expect(sections.map((s) => s.title), ['Финансы', 'Студенты']);
    expect(sections.first.reports.single.key, 'payments');
  });

  group('a row', () {
    test('knows whose it is, unless there is no card for it', () {
      ReportRow row(Object? ref) => ReportRow.fromJson({'a': 1, '_ref': ref});
      expect(row({'type': 'clusterGroup', 'id': 4}).ref, (
        type: ReportRefType.clusterGroup,
        id: 4,
      ));
      expect(row({'type': 'transaction', 'id': 4}).ref, isNull);
      expect(row(null).ref, isNull);
    });

    test('a group with fewer students than it takes is marked', () {
      const row = ReportRow({'breakEvenStudents': 6, 'studentsCount': 4});
      expect(row.isBelowBreakEven('breakEvenStudents'), isTrue);
      expect(row.isBelowBreakEven('studentsCount'), isFalse);
      const full = ReportRow({'breakEvenStudents': 6, 'studentsCount': 6});
      expect(full.isBelowBreakEven('breakEvenStudents'), isFalse);
      const unknown = ReportRow({'breakEvenStudents': null});
      expect(unknown.isBelowBreakEven('breakEvenStudents'), isFalse);
    });
  });

  group('analytics', () {
    AnalyticsCard card(String key) => AnalyticsCard.fromJson({'key': key});

    test('the cards by group, an unknown one at the end', () {
      final groups = AnalyticsGroup.split([
        card('joined'),
        card('newOne'),
        card('expense'),
        card('left'),
      ]);
      expect(groups.map((g) => g.group), [
        AnalyticsGroup.money,
        AnalyticsGroup.students,
        AnalyticsGroup.other,
      ]);
      expect(groups[1].cards.map((c) => c.figure.key), ['joined', 'left']);
    });

    test('what a change means depends on the figure', () {
      bool? good(String key, num delta) =>
          AnalyticsGroup.of(key).growthOf(key).isGood(delta);
      expect(good('cashIncome', 5), isTrue);
      expect(good('expense', 5), isFalse);
      expect(good('removed', -5), isTrue);
      expect(good('salary', 5), isNull);
      expect(good('newOne', 5), isNull);
      expect(good('cashIncome', 0), isNull);
    });

    test('a point of the money chart is a day or a month', () {
      List<String> names(String label) {
        final column = cashFlowColumns(_l10n, [
          AnalyticsPoint(label: label, values: const {'income': 5}),
        ]).single;
        expect(column.values, [5, 0]);
        return [column.mark, column.title];
      }

      expect(names('01.11.2026'), ['1\u00A0нояб', '01.11.2026']);
      expect(names('11.2026').last, 'Ноябрь 2026');
      expect(names('IV квартал'), ['IV квартал', 'IV квартал']);
    });
  });
}
