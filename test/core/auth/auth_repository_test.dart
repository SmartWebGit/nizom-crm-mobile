import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_repository.dart';
import 'package:nizom_crm_mobile/core/auth/auth_tokens.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';

import '../../support/fake_http_adapter.dart';

const _pair = {
  'accessToken': 'jwt.access',
  'accessTokenExpiresAt': '2026-12-07T10:30:00+00:00',
  'refreshToken': '9F2C',
  'refreshTokenExpiresAt': '2027-01-06T10:00:00+00:00',
};

void main() {
  Future<AuthTokens> login(FakeHttpAdapter adapter) =>
      AuthRepository(fakeDio(adapter))
          .login(username: 'mentor1', password: 'secret');

  TypeMatcher<ApiException> apiError(ApiErrorKind kind) =>
      isA<ApiException>().having((e) => e.kind, 'kind', kind);

  test(
    'posts the credentials to /Account/login and returns the pair',
    () async {
      final adapter = FakeHttpAdapter.json({
        'statusCode': 200,
        'data': _pair,
        'message': null,
      });

      final tokens = await login(adapter);
      expect(tokens.accessToken, 'jwt.access');
      expect(tokens.refreshToken, '9F2C');
      expect(tokens.accessTokenExpiresAt, DateTime.utc(2026, 12, 7, 10, 30));
      expect(tokens.refreshTokenExpiresAt, DateTime.utc(2027, 1, 6, 10));

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/Account/login');
      expect(request.data, {'username': 'mentor1', 'password': 'secret'});
    },
  );

  test('an answer without both tokens is an error, not a session', () async {
    for (final data in <Object?>[
      null,
      '',
      'old.jwt.string',
      {..._pair, 'refreshToken': null},
      {..._pair, 'accessToken': ''},
    ]) {
      final adapter = FakeHttpAdapter.json({'statusCode': 200, 'data': data});
      await expectLater(
        login(adapter),
        throwsA(apiError(ApiErrorKind.unknown)),
        reason: '$data',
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
      'statusCode': 400,
      'message': 'Неверное имя пользователя или пароль',
    }, statusCode: 400);

    await expectLater(
      login(adapter),
      throwsA(
        apiError(ApiErrorKind.badRequest).having(
          (e) => e.serverMessage,
          'serverMessage',
          'Неверное имя пользователя или пароль',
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

  test('refresh posts the refresh token and returns the new pair', () async {
    final adapter = FakeHttpAdapter.json({'statusCode': 200, 'data': _pair});
    final tokens = await AuthRepository(fakeDio(adapter)).refresh('old');

    expect(tokens.refreshToken, '9F2C');
    final request = adapter.requests.single;
    expect(request.path, '/Account/refresh');
    expect(request.data, {'refreshToken': 'old'});
  });

  test('a refused refresh keeps its status and code', () async {
    final adapter = FakeHttpAdapter.json({
      'code': 'REFRESH_TOKEN_ALREADY_ROTATED',
    }, statusCode: 409);
    await expectLater(
      AuthRepository(fakeDio(adapter)).refresh('old'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 409)
            .having((e) => e.code, 'code', 'REFRESH_TOKEN_ALREADY_ROTATED'),
      ),
    );
  });

  test('logout posts the refresh token', () async {
    final adapter = FakeHttpAdapter.json({'statusCode': 200});
    await AuthRepository(fakeDio(adapter)).logout('mine');

    final request = adapter.requests.single;
    expect(request.path, '/Account/logout');
    expect(request.data, {'refreshToken': 'mine'});
  });
}
