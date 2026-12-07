import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_tokens.dart';
import 'package:nizom_crm_mobile/core/auth/token_storage.dart';

String _jwt(Map<String, Object?> claims) {
  String part(Map<String, Object?> map) =>
      base64Url.encode(utf8.encode(jsonEncode(map))).replaceAll('=', '');
  return '${part({'alg': 'none'})}.${part(claims)}.sig';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final pair = AuthTokens(
    accessToken: 'access',
    refreshToken: 'refresh',
    accessTokenExpiresAt: DateTime.utc(2026, 12, 7, 10, 30),
    refreshTokenExpiresAt: DateTime.utc(2027, 1, 6, 10),
  );

  test('the pair is saved and read back whole', () async {
    FlutterSecureStorage.setMockInitialValues({});
    await TokenStorage().write(pair);

    final read = await TokenStorage().read();
    expect(read?.accessToken, 'access');
    expect(read?.refreshToken, 'refresh');
    expect(read?.accessTokenExpiresAt, pair.accessTokenExpiresAt);
    expect(read?.refreshTokenExpiresAt, pair.refreshTokenExpiresAt);
  });

  test(
    'a sign-in from before the pair is kept until its JWT runs out',
    () async {
      final exp = DateTime.utc(2026, 12, 9);
      final legacy = _jwt({
        'role': 'Mentor',
        'exp': exp.millisecondsSinceEpoch ~/ 1000,
      });
      FlutterSecureStorage.setMockInitialValues({'auth_token': legacy});

      final read = await TokenStorage().read();
      expect(read?.accessToken, legacy);
      expect(read?.refreshToken, isNull);
      expect(read?.accessTokenExpiresAt, exp);
    },
  );

  test('saving a pair drops the old single token', () async {
    FlutterSecureStorage.setMockInitialValues({'auth_token': 'old'});
    await TokenStorage().write(pair);
    expect(await const FlutterSecureStorage().read(key: 'auth_token'), isNull);
  });

  test(
    'clear removes everything; a damaged entry reads as signed out',
    () async {
      FlutterSecureStorage.setMockInitialValues({'auth_token': 'old'});
      final storage = TokenStorage();
      await storage.write(pair);
      await storage.clear();
      expect(await TokenStorage().read(), isNull);

      FlutterSecureStorage.setMockInitialValues({'auth_tokens': '{broken'});
      expect(await TokenStorage().read(), isNull);
    },
  );
}
