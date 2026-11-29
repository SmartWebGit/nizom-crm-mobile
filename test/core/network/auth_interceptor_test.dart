import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/network/auth_interceptor.dart';

import '../../support/fake_http_adapter.dart';

void main() {
  late FakeHttpAdapter adapter;
  late Dio dio;
  late int signOuts;
  String? token;

  void build({int statusCode = 200}) {
    signOuts = 0;
    adapter = FakeHttpAdapter.json({'ok': true}, statusCode: statusCode);
    dio = fakeDio(adapter)
      ..interceptors.add(
        AuthInterceptor(
          readToken: () async => token,
          onUnauthorized: () => signOuts++,
        ),
      );
  }

  test('adds the bearer token to a request', () async {
    token = 'abc.def.ghi';
    build();
    await dio.get<Object?>('/Groups');
    expect(
      adapter.requests.single.headers['Authorization'],
      'Bearer abc.def.ghi',
    );
  });

  test('sends no Authorization header without a token', () async {
    token = null;
    build();
    await dio.get<Object?>('/Auth/login');
    expect(
      adapter.requests.single.headers.containsKey('Authorization'),
      isFalse,
    );
  });

  test(
    'a 401 signs the user out and the error still reaches the caller',
    () async {
      token = 'expired';
      build(statusCode: 401);
      await expectLater(
        dio.get<Object?>('/Groups'),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'statusCode',
            401,
          ),
        ),
      );
      expect(signOuts, 1);
    },
  );

  test('other errors do not sign the user out', () async {
    for (final status in [400, 403, 404, 500]) {
      token = 'valid';
      build(statusCode: status);
      await expectLater(
        dio.get<Object?>('/Groups'),
        throwsA(isA<DioException>()),
      );
      expect(signOuts, 0, reason: 'status $status');
    }
  });
}
