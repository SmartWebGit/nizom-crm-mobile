import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_repository.dart';
import 'package:nizom_crm_mobile/core/auth/auth_tokens.dart';
import 'package:nizom_crm_mobile/core/auth/token_storage.dart';

import '../../support/fake_token_storage.dart';

String _jwt(DateTime expiresAt) {
  String part(Map<String, Object?> map) =>
      base64Url.encode(utf8.encode(jsonEncode(map))).replaceAll('=', '');
  return '${part({'alg': 'none'})}.${part({'UserId': '7', 'role': 'Mentor', 'exp': expiresAt.millisecondsSinceEpoch ~/ 1000})}.sig';
}

class _Repo extends AuthRepository {
  _Repo() : super(Dio());

  final loggedOut = <String>[];

  @override
  Future<void> logout(String refreshToken) async => loggedOut.add(refreshToken);
}

void main() {
  final now = DateTime.now().toUtc();
  final expired = now.subtract(const Duration(hours: 1));

  late FakeTokenStorage storage;
  late _Repo repo;

  ProviderContainer container() {
    final c = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(storage),
        authRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() => repo = _Repo());

  test(
    'an expired access token with a live refresh token opens the app',
    () async {
      storage = FakeTokenStorage(
        AuthTokens(
          accessToken: _jwt(expired),
          refreshToken: 'refresh',
          accessTokenExpiresAt: expired,
          refreshTokenExpiresAt: now.add(const Duration(days: 29)),
        ),
      );
      final session = await container().read(authControllerProvider.future);
      expect(session?.user.id, '7');
      expect(storage.tokens, isNotNull);
    },
  );

  test('nothing to refresh with: the login screen, tokens cleared', () async {
    for (final tokens in [
      AuthTokens(accessToken: _jwt(expired)),
      AuthTokens(
        accessToken: _jwt(expired),
        refreshToken: 'refresh',
        refreshTokenExpiresAt: expired,
      ),
    ]) {
      storage = FakeTokenStorage(tokens);
      expect(await container().read(authControllerProvider.future), isNull);
      expect(storage.tokens, isNull);
    }
  });

  test('sign out clears the phone and tells the server', () async {
    storage = FakeTokenStorage(
      AuthTokens(
        accessToken: _jwt(now.add(const Duration(minutes: 30))),
        refreshToken: 'mine',
      ),
    );
    final c = container();
    await c.read(authControllerProvider.future);
    await c.read(authControllerProvider.notifier).logout();

    expect(c.read(authControllerProvider).value, isNull);
    expect(storage.tokens, isNull);
    expect(repo.loggedOut, ['mine']);
  });
}
