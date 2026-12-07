import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_token_manager.dart';
import 'package:nizom_crm_mobile/core/auth/auth_tokens.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/auth_interceptor.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/fake_token_storage.dart';

void main() {
  late FakeTokenStorage storage;
  late FakeHttpAdapter adapter;
  late Dio dio;
  late int sessionEnds;
  late List<String> refreshes;
  late AuthTokenManager manager;

  /// The API answers [status] to every request, except 200 to the bearer in [acceptedToken].
  void build({
    int status = 401,
    String? acceptedToken = 'access-2',
    Future<AuthTokens> Function(String token)? refresh,
  }) {
    sessionEnds = 0;
    refreshes = [];
    adapter = FakeHttpAdapter((options) async {
      final accepted =
          options.headers['Authorization'] == 'Bearer $acceptedToken';
      return jsonBody({'ok': accepted}, statusCode: accepted ? 200 : status);
    });
    final tokens = manager = AuthTokenManager(
      storage: storage,
      refresh: (token) {
        refreshes.add(token);
        return refresh?.call(token) ?? Future.value(tokenPair('2'));
      },
      delay: (_) async {},
    );
    dio = fakeDio(adapter);
    dio.interceptors.add(
      AuthInterceptor(
        tokens: tokens,
        onSessionExpired: () => sessionEnds++,
        retry: dio.fetch,
      ),
    );
  }

  setUp(() => storage = FakeTokenStorage(tokenPair('1')));

  Matcher dioStatus(int status) => throwsA(
    isA<DioException>().having(
      (e) => e.response?.statusCode,
      'statusCode',
      status,
    ),
  );

  test('adds the bearer token to a request', () async {
    build(status: 200, acceptedToken: 'access-1');
    await dio.get<Object?>('/Groups');
    expect(adapter.requests.single.headers['Authorization'], 'Bearer access-1');
  });

  test('sends no Authorization header when signed out', () async {
    storage = FakeTokenStorage();
    build(status: 200);
    await dio.get<Object?>('/Groups');
    expect(
      adapter.requests.single.headers.containsKey('Authorization'),
      isFalse,
    );
  });

  test(
    'a 401 REFRESH_TOKEN_INVALID ends the session without a refresh',
    () async {
      build();
      adapter = FakeHttpAdapter(
        (_) async => jsonBody({
          'statusCode': 401,
          'code': AuthInterceptor.refreshTokenInvalidCode,
        }, statusCode: 401),
      );
      dio.httpClientAdapter = adapter;

      await expectLater(dio.post<Object?>('/devices'), dioStatus(401));
      expect(refreshes, isEmpty);
      expect(sessionEnds, 1);
      expect(adapter.requests, hasLength(1));
    },
  );

  test('a 401 refreshes the pair and repeats the request once', () async {
    build();
    final response = await dio.get<Map<String, dynamic>>('/Groups');

    expect(response.data, {'ok': true});
    expect(refreshes, ['refresh-1']);
    expect(adapter.requests.map((r) => r.headers['Authorization']), [
      'Bearer access-1',
      'Bearer access-2',
    ]);
    expect(storage.tokens?.refreshToken, 'refresh-2');
    expect(sessionEnds, 0);
  });

  test('a token about to run out is refreshed before the request', () async {
    storage = FakeTokenStorage(
      tokenPair('1', accessIn: const Duration(seconds: 20)),
    );
    build();
    await dio.get<Object?>('/Groups');
    expect(adapter.requests.single.headers['Authorization'], 'Bearer access-2');
  });

  test('several 401 at once make one refresh', () async {
    build();
    await Future.wait([
      dio.get<Object?>('/Groups'),
      dio.get<Object?>('/Students'),
      dio.get<Object?>('/Lessons'),
    ]);
    expect(refreshes, ['refresh-1']);
  });

  test('a multipart body is sent again on the repeat', () async {
    build();
    await dio.put<Object?>(
      '/User/profile-picture',
      data: FormData.fromMap({'name': 'me'}),
    );
    expect(adapter.requests, hasLength(2));
    final repeat = adapter.requests.last;
    expect(repeat.data, isA<FormData>());
    // The copy keeps the boundary, so the header still matches the body.
    expect(
      repeat.headers[Headers.contentTypeHeader].toString(),
      contains((repeat.data as FormData).boundary),
    );
  });

  test('the repeat keeps the Idempotency-Key of the press', () async {
    build();
    await dio.post<Object?>(
      '/Payments',
      options: Options(headers: {'Idempotency-Key': 'press-1'}),
    );
    expect(adapter.requests.map((r) => r.headers['Idempotency-Key']), [
      'press-1',
      'press-1',
    ]);
  });

  test('without a session the request is not sent at all', () async {
    storage = FakeTokenStorage(
      tokenPair('1', accessIn: const Duration(seconds: 20)),
    );
    build(
      refresh: (_) async => throw const ApiException(
        kind: ApiErrorKind.unauthorized,
        statusCode: 401,
      ),
    );
    await expectLater(dio.get<Object?>('/Groups'), dioStatus(401));
    expect(adapter.requests, isEmpty);
    expect(sessionEnds, 1);
  });

  test('a 401 that comes back after a sign-out is not repeated', () async {
    build();
    final signedOutMeanwhile = FakeHttpAdapter((options) async {
      await manager.clear();
      await manager.startSession(tokenPair('other'));
      return jsonBody(null, statusCode: 401);
    });
    dio.httpClientAdapter = signedOutMeanwhile;
    await expectLater(dio.get<Object?>('/Groups'), dioStatus(401));
    expect(signedOutMeanwhile.requests, hasLength(1));
    expect(refreshes, isEmpty);
    expect(sessionEnds, 0);
  });

  test('a dead refresh token ends the session', () async {
    build(
      refresh: (_) async => throw const ApiException(
        kind: ApiErrorKind.unauthorized,
        statusCode: 401,
        code: 'REFRESH_TOKEN_INVALID',
      ),
    );
    await expectLater(dio.get<Object?>('/Groups'), dioStatus(401));
    expect(sessionEnds, 1);
    expect(adapter.requests, hasLength(1));
  });

  test('a 401 with the fresh token ends the session', () async {
    build(acceptedToken: null);
    await expectLater(dio.get<Object?>('/Groups'), dioStatus(401));
    expect(refreshes, ['refresh-1']);
    expect(sessionEnds, 1);
  });

  test(
    'no network for the refresh fails the request, not the session',
    () async {
      build(
        refresh: (_) async =>
            throw const ApiException(kind: ApiErrorKind.noConnection),
      );
      await expectLater(dio.get<Object?>('/Groups'), dioStatus(401));
      expect(sessionEnds, 0);
      expect(storage.tokens?.refreshToken, 'refresh-1');
    },
  );

  test('other errors neither refresh nor end the session', () async {
    for (final status in [400, 403, 404, 500]) {
      build(status: status, acceptedToken: null);
      await expectLater(dio.get<Object?>('/Groups'), dioStatus(status));
      expect(refreshes, isEmpty, reason: 'status $status');
      expect(sessionEnds, 0, reason: 'status $status');
    }
  });
}
