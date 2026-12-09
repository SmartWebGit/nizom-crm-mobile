import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_token_manager.dart';
import 'package:nizom_crm_mobile/core/auth/auth_tokens.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';

import '../../support/fake_token_storage.dart';

void main() {
  late FakeTokenStorage storage;
  late List<String> sent;
  late List<Duration> waits;
  late Future<AuthTokens> Function(String token) server;

  AuthTokenManager manager() => AuthTokenManager(
    storage: storage,
    refresh: (token) {
      sent.add(token);
      return server(token);
    },
    delay: (duration) async => waits.add(duration),
  );

  setUp(() {
    storage = FakeTokenStorage(tokenPair('1'));
    sent = [];
    waits = [];
    server = (_) async => tokenPair('2');
  });

  ApiException error(int status, {String? code}) => ApiException(
    kind: status == 429 ? ApiErrorKind.tooManyRequests : ApiErrorKind.unknown,
    statusCode: status,
    code: code,
  );

  group('freshAccessToken', () {
    test('a token with time left goes out as it is', () async {
      expect(await manager().freshAccessToken(), 'access-1');
      expect(sent, isEmpty);
    });

    test('a token that runs out within a minute is refreshed first', () async {
      storage = FakeTokenStorage(
        tokenPair('1', accessIn: const Duration(seconds: 30)),
      );
      expect(await manager().freshAccessToken(), 'access-2');
      expect(sent, ['refresh-1']);
      expect(storage.tokens?.refreshToken, 'refresh-2');
    });

    test('an old sign-in without a refresh token is not refreshed', () async {
      storage = FakeTokenStorage(
        AuthTokens(
          accessToken: 'legacy',
          accessTokenExpiresAt: DateTime.now().toUtc(),
        ),
      );
      expect(await manager().freshAccessToken(), 'legacy');
      expect(sent, isEmpty);
    });

    test('no network: the current token still goes out', () async {
      storage = FakeTokenStorage(
        tokenPair('1', accessIn: const Duration(seconds: 30)),
      );
      server = (_) async =>
          throw const ApiException(kind: ApiErrorKind.noConnection);
      expect(await manager().freshAccessToken(), 'access-1');
    });

    test('a dead refresh token ends the session', () async {
      storage = FakeTokenStorage(
        tokenPair('1', accessIn: const Duration(seconds: 30)),
      );
      server = (_) async => throw error(401, code: 'REFRESH_TOKEN_INVALID');
      await expectLater(
        manager().freshAccessToken(),
        throwsA(isA<SessionExpiredException>()),
      );
    });

    test(
      'no second early refresh within a minute (a clock that runs fast)',
      () async {
        storage = FakeTokenStorage(
          tokenPair('1', accessIn: const Duration(seconds: 30)),
        );
        server = (_) async =>
            tokenPair('2', accessIn: const Duration(seconds: 30));
        final tokens = manager();
        expect(await tokens.freshAccessToken(), 'access-2');
        expect(await tokens.freshAccessToken(), 'access-2');
        expect(sent, ['refresh-1']);
      },
    );
  });

  group('refreshAfter', () {
    test('requests at the same time share one refresh', () async {
      final answer = Completer<AuthTokens>();
      server = (_) => answer.future;
      final tokens = manager();

      final first = tokens.refreshAfter('access-1');
      final second = tokens.refreshAfter('access-1');
      answer.complete(tokenPair('2'));

      expect((await first).accessToken, 'access-2');
      expect((await second).accessToken, 'access-2');
      expect(sent, ['refresh-1']);
      expect(storage.writes, 1);
    });

    test(
      'a request sent with an older token just takes the current one',
      () async {
        final tokens = await manager().refreshAfter('access-0');
        expect(tokens.accessToken, 'access-1');
        expect(sent, isEmpty);
      },
    );

    test('401 and 400 from the server end the session', () async {
      for (final status in [400, 401]) {
        server = (_) async => throw error(status);
        await expectLater(
          manager().refreshAfter('access-1'),
          throwsA(isA<SessionExpiredException>()),
          reason: 'status $status',
        );
      }
    });

    test('nothing saved, or a refresh token that ran out, ends the session '
        'without asking the server', () async {
      for (final saved in [
        null,
        tokenPair('1', refreshIn: const Duration(seconds: -1)),
      ]) {
        storage = FakeTokenStorage(saved);
        await expectLater(
          manager().refreshAfter('access-1'),
          throwsA(isA<SessionExpiredException>()),
        );
      }
      expect(sent, isEmpty);
    });

    test('429 is tried again later with the same token', () async {
      var calls = 0;
      server = (_) async {
        if (++calls < 3) throw error(429);
        return tokenPair('2');
      };
      expect(
        (await manager().refreshAfter('access-1')).accessToken,
        'access-2',
      );
      expect(sent, ['refresh-1', 'refresh-1', 'refresh-1']);
      expect(waits, AuthTokenManager.rateLimitDelays);
    });

    test('429 three times fails this request but keeps the session', () async {
      server = (_) async => throw error(429);
      await expectLater(
        manager().refreshAfter('access-1'),
        throwsA(isA<ApiException>()),
      );
      expect(storage.tokens?.refreshToken, 'refresh-1');
    });

    test(
      '409 ALREADY_ROTATED is tried once more with the same token',
      () async {
        var calls = 0;
        server = (_) async {
          if (++calls == 1) {
            throw error(409, code: RefreshErrorCodes.alreadyRotated);
          }
          return tokenPair('2');
        };
        expect(
          (await manager().refreshAfter('access-1')).accessToken,
          'access-2',
        );
        expect(sent, ['refresh-1', 'refresh-1']);
        expect(waits, isEmpty);
      },
    );

    test('409 ALREADY_ROTATED twice picks up the pair stored by someone else '
        'and sends the old token no more', () async {
      server = (_) async =>
          throw error(409, code: RefreshErrorCodes.alreadyRotated);
      final tokens = AuthTokenManager(
        storage: storage,
        refresh: (token) {
          sent.add(token);
          return server(token);
        },
        delay: (duration) async {
          waits.add(duration);
          if (waits.length == 2) storage.onDisk = tokenPair('3');
        },
      );

      expect((await tokens.refreshAfter('access-1')).accessToken, 'access-3');
      expect(sent, ['refresh-1', 'refresh-1']);
    });

    test('409 with no new pair in ~30 s ends the session', () async {
      server = (_) async =>
          throw error(409, code: RefreshErrorCodes.alreadyRotated);
      await expectLater(
        manager().refreshAfter('access-1'),
        throwsA(isA<SessionExpiredException>()),
      );
      expect(sent, ['refresh-1', 'refresh-1']);
      expect(waits, hasLength(AuthTokenManager.rotationPolls));
    });

    test('a sign-out during a refresh throws its answer away', () async {
      final answer = Completer<AuthTokens>();
      server = (_) => answer.future;
      final tokens = manager();

      final refresh = tokens.refreshAfter('access-1');
      await tokens.clear();
      answer.complete(tokenPair('2'));

      await expectLater(refresh, throwsA(isA<SessionChangedException>()));
      expect(storage.tokens, isNull);
    });

    test('a lost answer is tried again with the same token '
        '(the server gives it a new pair within 30 s)', () async {
      var calls = 0;
      server = (_) async {
        if (++calls < 3) {
          throw const ApiException(kind: ApiErrorKind.noConnection);
        }
        return tokenPair('2');
      };
      expect(
        (await manager().refreshAfter('access-1')).accessToken,
        'access-2',
      );
      expect(sent, ['refresh-1', 'refresh-1', 'refresh-1']);
      expect(waits, AuthTokenManager.lostAnswerRetryDelays);
      expect(storage.tokens?.refreshToken, 'refresh-2');
    });

    test('no answer at all fails this request but keeps the session', () async {
      server = (_) async =>
          throw const ApiException(kind: ApiErrorKind.noConnection);
      await expectLater(
        manager().refreshAfter('access-1'),
        throwsA(isA<ApiException>()),
      );
      expect(
        sent,
        hasLength(1 + AuthTokenManager.lostAnswerRetryDelays.length),
      );
      expect(storage.tokens?.refreshToken, 'refresh-1');
    });

    test(
      'a lost answer is not tried again once the window has passed',
      () async {
        var clock = DateTime.utc(2026, 12, 9, 10);
        server = (_) async {
          clock = clock.add(AuthTokenManager.lostAnswerWindow);
          throw const ApiException(kind: ApiErrorKind.noConnection);
        };
        final tokens = AuthTokenManager(
          storage: storage,
          refresh: (token) {
            sent.add(token);
            return server(token);
          },
          now: () => clock,
          delay: (duration) async => waits.add(duration),
        );

        await expectLater(
          tokens.refreshAfter('access-1'),
          throwsA(isA<ApiException>()),
        );
        expect(sent, ['refresh-1']);
        expect(waits, isEmpty);
      },
    );

    test(
      'a lost answer and then 409 twice ends the session without waiting',
      () async {
        var calls = 0;
        server = (_) async => throw ++calls == 1
            ? const ApiException(kind: ApiErrorKind.noConnection)
            : error(409, code: RefreshErrorCodes.alreadyRotated);
        await expectLater(
          manager().refreshAfter('access-1'),
          throwsA(isA<SessionExpiredException>()),
        );
        expect(sent, ['refresh-1', 'refresh-1', 'refresh-1']);
        expect(waits, [AuthTokenManager.lostAnswerRetryDelays.first]);
      },
    );

    test(
      '409 twice after this phone lost its own answer ends the session at once '
      '(the new pair is gone, the old token must not be sent again)',
      () async {
        var lost = true;
        server = (_) async => throw lost
            ? const ApiException(kind: ApiErrorKind.noConnection)
            : error(409, code: RefreshErrorCodes.alreadyRotated);
        final tokens = manager();

        await expectLater(
          tokens.refreshAfter('access-1'),
          throwsA(isA<ApiException>()),
        );
        lost = false;
        waits.clear();
        await expectLater(
          tokens.refreshAfter('access-1'),
          throwsA(isA<SessionExpiredException>()),
        );
        expect(waits, isEmpty);
      },
    );
  });
}
