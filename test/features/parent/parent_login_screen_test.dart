import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_repository.dart';
import 'package:nizom_crm_mobile/core/auth/auth_tokens.dart';
import 'package:nizom_crm_mobile/core/auth/token_storage.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/features/parent/presentation/screens/parent_login_screen.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/fake_token_storage.dart';
import '../../support/test_app.dart';

String _fakeParentJwt() {
  String b64(Map<String, Object?> map) =>
      base64Url.encode(utf8.encode(jsonEncode(map))).replaceAll('=', '');
  final header = b64({'alg': 'HS256', 'typ': 'JWT'});
  final payload = b64({
    'role': 'Parent',
    'PrincipalType': 'Parent',
    'UserId': '701',
    'nameid': '701',
  });
  return '$header.$payload.sig';
}

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository() : super(fakeDio(FakeHttpAdapter.json(const {})));

  String? lastSentPhone;
  String? lastVerifyPhone;
  String? lastVerifyCode;
  Object? verifyError;

  @override
  Future<void> sendParentCode(String phone) async {
    lastSentPhone = phone;
  }

  @override
  Future<AuthTokens> verifyParentCode({
    required String phone,
    required String code,
  }) async {
    lastVerifyPhone = phone;
    lastVerifyCode = code;
    if (verifyError != null) throw verifyError!;
    return AuthTokens(
      accessToken: _fakeParentJwt(),
      refreshToken: 'refresh-parent-1',
    );
  }
}

void main() {
  group('AuthRepository parent endpoints', () {
    test('sendParentCode posts phone to /parent/auth/send-code', () async {
      final adapter = FakeHttpAdapter.json({'statusCode': 200, 'data': null});
      final repo = AuthRepository(fakeDio(adapter));

      await repo.sendParentCode('931234567');

      final req = adapter.requests.single;
      expect(req.method, 'POST');
      expect(req.path, '/parent/auth/send-code');
      expect(req.data, {'phone': '931234567'});
    });

    test('verifyParentCode posts phone+code to /parent/auth/verify', () async {
      final jwt = _fakeParentJwt();
      final adapter = FakeHttpAdapter.json({
        'statusCode': 200,
        'data': {'accessToken': jwt, 'refreshToken': 'ref-123'},
      });
      final repo = AuthRepository(fakeDio(adapter));

      final tokens = await repo.verifyParentCode(
        phone: '931234567',
        code: '123456',
      );

      final req = adapter.requests.single;
      expect(req.method, 'POST');
      expect(req.path, '/parent/auth/verify');
      expect(req.data, {'phone': '931234567', 'code': '123456'});
      expect(tokens.accessToken, jwt);
      expect(tokens.refreshToken, 'ref-123');
    });
  });

  testWidgets(
    'ParentLoginScreen validates phone, handles 400/429 on OTP, and signs in',
    (tester) async {
      final repo = _FakeAuthRepository();
      final storage = FakeTokenStorage();

      await pumpApp(
        tester,
        const ParentLoginScreen(),
        scaffold: false,
        overrides: [
          authRepositoryProvider.overrideWithValue(repo),
          tokenStorageProvider.overrideWithValue(storage),
        ],
      );

      expect(find.text('Вход для родителей'), findsOneWidget);

      // Invalid phone rejected locally without hitting the server.
      await tester.enterText(find.byType(EditableText), '12345');
      await tester.tap(find.text('Получить код'));
      await tester.pumpAndSettle();
      expect(find.text('Введите таджикский номер телефона'), findsOneWidget);
      expect(repo.lastSentPhone, isNull);

      // Valid Tajik phone transitions to step 2 (code input).
      await tester.enterText(find.byType(EditableText), '+992 93 123 45 67');
      await tester.tap(find.text('Получить код'));
      await tester.pump();
      await tester.pump(AppMotion.base);
      expect(find.text('Код из SMS'), findsOneWidget);
      expect(repo.lastSentPhone, '+992 93 123 45 67');

      // "Change number" goes back to step 1.
      await tester.tap(find.text('Изменить номер'));
      await tester.pump();
      await tester.pump(AppMotion.base);
      expect(find.text('Вход для родителей'), findsOneWidget);

      // Request code again; 429 on verify unlocks immediate resend button.
      await tester.tap(find.text('Получить код'));
      await tester.pump();
      await tester.pump(AppMotion.base);

      repo.verifyError = const ApiException(
        kind: ApiErrorKind.tooManyRequests,
        statusCode: 429,
        serverMessage: 'Слишком много неверных попыток. Запросите новый код',
      );
      await tester.enterText(find.byType(EditableText), '111111');
      await tester.tap(find.text('Войти'));
      await tester.pump();
      expect(
        find.text('Слишком много неверных попыток. Запросите новый код'),
        findsOneWidget,
      );
      expect(find.text('Отправить ещё раз'), findsOneWidget);

      // Resend clears old OTP digits, then valid 6-digit code signs in as Role.parent.
      await tester.tap(find.text('Отправить ещё раз'));
      await tester.pump();

      repo.verifyError = null;
      await tester.enterText(find.byType(EditableText), '654321');
      await tester.tap(find.text('Войти'));
      await tester.pump();

      expect(repo.lastVerifyCode, '654321');
      final element = tester.element(find.byType(ParentLoginScreen));
      final container = ProviderScope.containerOf(element);
      expect(container.read(currentRoleProvider), Role.parent);
    },
  );
}
