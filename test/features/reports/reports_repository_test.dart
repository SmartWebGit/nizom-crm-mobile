import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/server_file.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/reports/data/report_templates_repository.dart';
import 'package:nizom_crm_mobile/features/reports/data/reports_repository.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_period_preset.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_sort.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_template.dart';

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
      expect(file.mimeType, ExcelFile.excelMimeType);
    },
  );

  group('pdf', () {
    FakeHttpAdapter pdf() => FakeHttpAdapter(
      (_) async => ResponseBody.fromBytes(Uint8List.fromList([1]), 200),
    );

    test('of a report: POST the same request, a name of our own', () async {
      final adapter = pdf();
      final file = await ReportsRepository(fakeDio(adapter)).pdf(
        'payments',
        const ReportQuery(columns: ['student', 'amount']),
        centerId: 4,
      );

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/Reports/payments/pdf');
      expect((request.data as Map)['columns'], ['student', 'amount']);
      expect((request.data as Map)['centerId'], 4);
      expect(file.mimeType, ServerFile.pdfMimeType);
      expect(file.fileName, 'payments_${dushanbeToday()}.pdf');
    });

    test('of the analytics: GET with the dates', () async {
      final adapter = pdf();
      await ReportsRepository(fakeDio(adapter))
          .analyticsPdf(from: DateTime(2026, 12), to: DateTime(2026, 12, 15));

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(request.path, '/Reports/analytics/pdf');
      expect(request.queryParameters, {
        'from': '2026-12-01',
        'to': '2026-12-15',
      });
    });

    test('a refusal comes with the server reason', () async {
      final adapter = FakeHttpAdapter(
        (_) async => jsonBody({
          'statusCode': 400,
          'message': 'Слишком много столбцов для PDF',
        }, statusCode: 400),
      );
      await expectLater(
        ReportsRepository(fakeDio(adapter))
            .pdf('payments', const ReportQuery()),
        throwsA(
          isA<ApiException>().having(
            (e) => e.serverMessage,
            'serverMessage',
            'Слишком много столбцов для PDF',
          ),
        ),
      );
    });
  });

  group('templates', () {
    const draft = ReportTemplateDraft(
      name: ' Наличные ',
      isShared: true,
      periodPreset: ReportPeriodPreset.thisMonth,
      settings: ReportQuery(
        filters: {
          'method': ['cash'],
        },
        sort: ReportSort('amount', descending: true),
      ),
    );

    test('the list of one report, all on one page', () async {
      final adapter = FakeHttpAdapter.json(templatesBody);
      final templates = await ReportTemplatesRepository(fakeDio(adapter))
          .list('payments');

      final request = adapter.requests.single;
      expect(request.path, '/Reports/templates');
      expect(request.queryParameters, {
        'reportKey': 'payments',
        'pageNumber': 1,
        'pageSize': 200,
      });
      expect(templates.map((t) => t.id), [1, 2]);
    });

    test(
      'a new one is posted, a changed one is put, a deleted one goes',
      () async {
        final adapter = FakeHttpAdapter.json({'statusCode': 200, 'data': null});
        final repository = ReportTemplatesRepository(fakeDio(adapter));
        await repository.save(draft, reportKey: 'payments', centerId: 3);
        await repository.save(draft, reportKey: 'payments', id: 8);
        await repository.delete(8, centerId: 3);

        expect(
          [for (final r in adapter.requests) '${r.method} ${r.path}'],
          [
            'POST /Reports/templates',
            'PUT /Reports/templates/8',
            'DELETE /Reports/templates/8',
          ],
        );
        expect(adapter.requests.first.data, {
          'centerId': 3,
          'reportKey': 'payments',
          'name': 'Наличные',
          'isShared': true,
          'periodPreset': 'thisMonth',
          'settings': {
            'filters': {
              'method': ['cash'],
            },
            'columns': <String>[],
            'groupBy': null,
            'sort': {'key': 'amount', 'direction': 'desc'},
          },
        });
        expect(adapter.requests.last.queryParameters, {'centerId': 3});
      },
    );
  });
}
