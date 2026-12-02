import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_repository.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';

import '../../support/fake_http_adapter.dart';

void main() {
  Future<String> login(FakeHttpAdapter adapter) =>
      AuthRepository(fakeDio(adapter))
          .login(username: 'mentor1', password: 'secret');

  TypeMatcher<ApiException> apiError(ApiErrorKind kind) =>
      isA<ApiException>().having((e) => e.kind, 'kind', kind);

  test(
    'posts the credentials to /Account/login and returns the token',
    () async {
      final adapter = FakeHttpAdapter.json({
        'statusCode': 200,
        'data': 'jwt.token.value',
        'message': null,
      });

      expect(await login(adapter), 'jwt.token.value');

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/Account/login');
      expect(request.data, {'username': 'mentor1', 'password': 'secret'});
    },
  );

  test('an answer without a token is an error, not an empty session', () async {
    for (final data in [null, '']) {
      final adapter = FakeHttpAdapter.json({'statusCode': 200, 'data': data});
      await expectLater(
        login(adapter),
        throwsA(apiError(ApiErrorKind.unknown)),
      );
    }
  });

  test('an empty body is an error', () async {
    await expectLater(
      login(FakeHttpAdapter.json(null)),
      throwsA(apiError(ApiErrorKind.unknown)),
    );
  });

  test('a wrong password keeps the backend message', () async {
    final adapter = FakeHttpAdapter.json({
      'statusCode': 401,
      'message': 'Логин ё парол нодуруст',
    }, statusCode: 401);

    await expectLater(
      login(adapter),
      throwsA(
        apiError(ApiErrorKind.unauthorized).having(
          (e) => e.serverMessage,
          'serverMessage',
          'Логин ё парол нодуруст',
        ),
      ),
    );
  });

  test('a locked account comes back with its code', () async {
    final adapter = FakeHttpAdapter.json({
      'code': 'ACCOUNT_LOCKED_OUT',
      'message': 'locked',
    }, statusCode: 429);

    await expectLater(
      login(adapter),
      throwsA(
        apiError(ApiErrorKind.tooManyRequests)
            .having((e) => e.code, 'code', 'ACCOUNT_LOCKED_OUT'),
      ),
    );
  });
}
