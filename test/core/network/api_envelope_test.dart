import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';

Response<JsonObject> _response(JsonObject? body) => Response<JsonObject>(
  requestOptions: RequestOptions(path: '/test'),
  data: body,
  statusCode: 200,
);

String _name(JsonObject json) => json['name'] as String;

void main() {
  group('dataObject', () {
    test('reads data as one object', () {
      expect(
        _response({
          'data': {'name': 'FL-01'},
        }).dataObject(_name),
        'FL-01',
      );
    });

    test('missing data: orElse when given, else the given error', () {
      expect(
        _response({'data': null}).dataObject(_name, orElse: () => '—'),
        '—',
      );
      expect(
        () => _response(null).dataObject(_name),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.unknown,
          ),
        ),
      );
      expect(
        () => _response({'data': []}).dataObject(
          _name,
          missing: const ApiException(kind: ApiErrorKind.notFound),
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.notFound,
          ),
        ),
      );
    });
  });

  group('dataList', () {
    test('reads the objects and skips anything else', () {
      expect(
        _response({
          'data': [
            {'name': 'A'},
            7,
            null,
            {'name': 'B'},
          ],
        }).dataList(_name),
        ['A', 'B'],
      );
    });

    test('reads a list of texts and skips anything else', () {
      expect(
        _response({
          'data': ['Проезд', null, 3, 'Замена урока'],
        }).dataStrings(),
        ['Проезд', 'Замена урока'],
      );
      expect(_response({'data': null}).dataStrings(), isEmpty);
      expect(_response(null).dataStrings(), isEmpty);
    });

    test('missing data is an empty list, or an error when required', () {
      expect(_response({'data': null}).dataList(_name), isEmpty);
      expect(_response(null).dataList(_name), isEmpty);
      expect(
        () => _response({'data': null}).dataList(_name, required: true),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('page', () {
    test('reads the whole body as a page', () {
      final page = _response({
        'pageNumber': 2,
        'pageSize': 10,
        'totalPages': 3,
        'totalRecords': 25,
        'data': [
          {'name': 'A'},
        ],
      }).page(_name);
      expect(page.pageNumber, 2);
      expect(page.totalRecords, 25);
      expect(page.data, ['A']);
    });

    test('an answer without a body is an error', () {
      expect(() => _response(null).page(_name), throwsA(isA<ApiException>()));
    });
  });
}
