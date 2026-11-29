import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/shared/models/api_response.dart';

void main() {
  test('reads statusCode, message and data through fromData', () {
    final response = ApiResponse<String>.fromJson({
      'statusCode': 200,
      'message': 'ok',
      'data': {'name': 'Азиз'},
    }, (data) => (data! as Map)['name'] as String);
    expect(response.statusCode, 200);
    expect(response.message, 'ok');
    expect(response.data, 'Азиз');
  });

  test('missing fields: status 0, no message, fromData gets null', () {
    Object? seen = 'not called';
    final response = ApiResponse<int>.fromJson({}, (data) {
      seen = data;
      return 0;
    });
    expect(response.statusCode, 0);
    expect(response.message, isNull);
    expect(seen, isNull);
  });

  test('a fractional status code is truncated, not rejected', () {
    final response = ApiResponse<Object?>.fromJson({
      'statusCode': 201.0,
    }, (d) => d);
    expect(response.statusCode, 201);
  });
}
