import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/reports/data/reports_repository.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';

import '../../support/fake_http_adapter.dart';
import 'reports_fixtures.dart';

void main() {
  test('catalog: GET /Reports/catalog', () async {
    final adapter = FakeHttpAdapter.json(catalogBody);
    final reports = await ReportsRepository(fakeDio(adapter)).catalog();
    expect(adapter.requests.single.path, '/Reports/catalog');
    expect(reports, hasLength(2));
  });

  test('run: POST the request, a page of rows without their links', () async {
    final adapter = FakeHttpAdapter.json(runBody);
    final run = await ReportsRepository(fakeDio(adapter)).run(
      'payments',
      const ReportQuery().withFilters({
        'method': ['cash'],
      }),
      pageNumber: 2,
      pageSize: 30,
    );

    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/Reports/payments/run');
    final body = request.data as Map<String, Object?>;
    expect(body['centerId'], isNull);
    expect(body['pageNumber'], 2);
    expect(body['pageSize'], 30);
    expect(body['filters'], {
      'method': ['cash'],
    });

    expect(run.periodTitle, '1–15 декабря 2026');
    expect(run.columns.map((c) => c.key), ['student', 'amount', 'state']);
    expect(run.summary.single.value, 1500);
    expect(run.totals['amount'], 1500);
    expect(run.page.data, hasLength(2));
    expect(run.page.data.first.values.containsKey('_ref'), isFalse);
  });

  test('options: the depending values, the branch and one big page', () async {
    final adapter = FakeHttpAdapter.json({
      'statusCode': 200,
      'data': [
        {'value': 7, 'title': 'A1'},
      ],
    });
    final options = await ReportsRepository(fakeDio(adapter)).options(
      'groups',
      depends: {'courseId': 3, 'mentorId': null},
      centerId: 9,
    );

    final request = adapter.requests.single;
    expect(request.path, '/Reports/options/groups');
    expect(request.queryParameters, {
      'courseId': 3,
      'centerId': 9,
      'pageNumber': 1,
      'pageSize': ReportsRepository.optionsPageSize,
    });
    expect(options.single.title, 'A1');
  });

  test('analytics: from and to as dates', () async {
    final adapter = FakeHttpAdapter.json(analyticsBody);
    final analytics = await ReportsRepository(fakeDio(adapter))
        .analytics(from: DateTime(2026, 12), to: DateTime(2026, 12, 15));
    final request = adapter.requests.single;
    expect(request.path, '/Reports/analytics');
    expect(request.queryParameters, {'from': '2026-12-01', 'to': '2026-12-15'});
    expect(analytics.cards, hasLength(1));
  });

  test('attention: GET /Reports/attention', () async {
    final adapter = FakeHttpAdapter.json(attentionBody);
    final items = await ReportsRepository(fakeDio(adapter)).attention();
    expect(adapter.requests.single.path, '/Reports/attention');
    expect(items, hasLength(2));
  });

  test(
    'export: POST the same request, bytes and the server file name',
    () async {
      final bytes = Uint8List.fromList([1, 2, 3]);
      final adapter = FakeHttpAdapter(
        (_) async => ResponseBody.fromBytes(
          bytes,
          200,
          headers: {
            'content-disposition': ['attachment; filename="payments.xlsx"'],
          },
        ),
      );
      final file = await ReportsRepository(fakeDio(adapter))
          .export('payments', const ReportQuery());

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/Reports/payments/export');
      expect(request.responseType, ResponseType.bytes);
      expect(jsonEncode(request.data), contains('"period":null'));
      expect(file.fileName, 'payments.xlsx');
      expect(file.bytes, bytes);
    },
  );
}
