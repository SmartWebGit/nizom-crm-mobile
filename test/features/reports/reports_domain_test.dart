import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/network/server_file.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/reports/domain/attention_item.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_analytics.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_period_rules.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';

import 'reports_fixtures.dart';

Map<String, dynamic> _data(Map<String, Object> body) =>
    body['data']! as Map<String, dynamic>;

void main() {
  group('rights', () {
    test('reports are for the SuperAdmin, the Admin and the Manager', () {
      for (final path in [
        '/reports',
        '/reports/analytics',
        '/reports/attention',
        '/reports/payments',
        '/dashboard/finance',
        '/dashboard/schedule',
      ]) {
        expect(canAccessPath(Role.admin, path), isTrue, reason: path);
        expect(canAccessPath(Role.manager, path), isTrue, reason: path);
        expect(canAccessPath(Role.superAdmin, path), isTrue, reason: path);
        expect(canAccessPath(Role.mentor, path), isFalse, reason: path);
        expect(canAccessPath(Role.student, path), isFalse, reason: path);
      }
    });
  });

  group('catalog', () {
    test('reads reports, drops keyless ones and filters of unknown kinds', () {
      final reports = ReportDef.listFromJson(_data(catalogBody));
      expect(reports.map((r) => r.key), ['payments', 'debts']);

      final payments = reports.first;
      expect(payments.period.type, ReportPeriodType.range);
      expect(payments.period.required, isTrue);
      expect(payments.period.maxDays, 366);
      expect(payments.filters.map((f) => f.key), ['method', 'groupId']);
      expect(payments.filter('method')!.options.map((o) => o.title), [
        'Наличные',
        'Карта',
      ]);
      expect(payments.filter('groupId')!.source, 'groups');
      expect(payments.filter('groupId')!.dependsOn, ['courseId']);
      expect(payments.groupings.single.title, 'По дням');
      expect(reports.last.period.type, ReportPeriodType.month);
    });
  });

  group('query', () {
    test('the request body: period, set filters only, grouping, paging', () {
      final query = const ReportQuery()
          .withPeriod(from: DateTime(2026, 12), to: DateTime(2026, 12, 15))
          .withFilters({
            'method': ['cash'],
            'groupId': null,
            'q': ' ',
          })
          .withGroupBy('byDay');

      expect(query.activeFilters, 1);
      expect(query.toRequest(centerId: 3, pageNumber: 2, pageSize: 30), {
        'centerId': 3,
        'period': {'from': '2026-12-01', 'to': '2026-12-15'},
        'filters': {
          'method': ['cash'],
        },
        'columns': <String>[],
        'groupBy': 'byDay',
        'sort': null,
        'pageNumber': 2,
        'pageSize': 30,
      });
    });

    test('an empty query leaves the period to the server', () {
      expect(const ReportQuery().toRequest()['period'], isNull);
    });

    test('a month period is sent as YYYY-MM', () {
      final body = const ReportQuery()
          .withPeriod(month: DateTime(2026, 3, 17))
          .toRequest();
      expect(body['period'], {'month': '2026-03'});
    });

    test('a link opens the report with its own request', () {
      final card = AnalyticsCard.fromJson(
        (_data(analyticsBody)['cards'] as List).first as Map<String, dynamic>,
      );
      final link = card.link!;
      expect(link.reportKey, 'payments');
      expect(link.query.from, DateTime(2026, 12));
      expect(link.query.filters, {
        'method': ['cash'],
      });
      expect(
        link,
        ReportLink(
          'payments',
          const ReportQuery()
              .withPeriod(from: DateTime(2026, 12), to: DateTime(2026, 12, 15))
              .withFilters({
                'method': ['cash'],
              }),
        ),
      );
    });

    test('a link with no report is no link', () {
      expect(ReportLink.fromJson({'request': {}}), isNull);
      expect(ReportLink.fromJson(null), isNull);
    });
  });

  group('period rules', () {
    const spec = ReportPeriodSpec(
      type: ReportPeriodType.range,
      required: true,
      maxDays: 31,
    );

    test('the start after the end and a too long range are refused', () {
      expect(
        reportPeriodError(
          spec,
          ReportQuery(from: DateTime(2026, 12, 10), to: DateTime(2026, 12)),
        ),
        ReportPeriodError.startAfterEnd,
      );
      expect(
        reportPeriodError(
          spec,
          ReportQuery(from: DateTime(2026, 10), to: DateTime(2026, 12)),
        ),
        ReportPeriodError.tooLong,
      );
      expect(
        reportPeriodError(
          spec,
          ReportQuery(from: DateTime(2026, 12), to: DateTime(2026, 12, 31)),
        ),
        isNull,
      );
    });
  });

  group('analytics and attention', () {
    test('analytics reads cards, the delta and the chart points', () {
      final analytics = ReportAnalytics.fromJson(_data(analyticsBody));
      expect(analytics.previousFrom, DateTime(2026, 11, 16));
      final card = analytics.cards.single;
      expect(card.figure.value, 12000);
      expect(card.deltaPercent, 20);
      expect(analytics.charts.first.isCashFlow, isTrue);
      final chart = analytics.charts.last;
      expect(chart.series.single.key, 'income');
      expect(chart.points.map((p) => p.label), ['Английский', 'Математика']);
    });

    test('attention items: critical, count, value and link', () {
      final items = AttentionItem.listFromJson(_data(attentionBody));
      expect(items.first.critical, isTrue);
      expect(items.first.count, 4);
      expect(items.first.link!.query.filters, {'minDays': 30});
      expect(items.last.critical, isFalse);
      expect(items.last.link, isNull);
    });
  });

  group('excel file name', () {
    test('the UTF-8 name first, then the plain one, then the fallback', () {
      expect(
        fileNameFromDisposition(
          "attachment; filename=\"a.xlsx\"; filename*=UTF-8''%D0%9F%D0%BB%D0%B0%D1%82%D0%B5%D0%B6%D0%B8.xlsx",
          fallback: 'x.xlsx',
        ),
        'Платежи.xlsx',
      );
      expect(
        fileNameFromDisposition(
          'attachment; filename="debts.xlsx"',
          fallback: 'x.xlsx',
        ),
        'debts.xlsx',
      );
      expect(fileNameFromDisposition(null, fallback: 'x.xlsx'), 'x.xlsx');
    });
  });
}
