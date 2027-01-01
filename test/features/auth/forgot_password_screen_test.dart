import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/auth/data/password_reset_repository.dart';
import 'package:nizom_crm_mobile/features/auth/domain/auth_error_codes.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/record_sounds.dart';
import 'support/fake_password_reset_repository.dart';

final _l10n = AppLocalizationsRu();

/// What the screen under "forgot password" handed back to the login screen below it.
class _Result {
  bool returned = false;
  String? username;
}

/// Opens "forgot password" on top of a stub login screen, the way the real app does, so closing
/// the screen and the login it hands back can be checked too.
Future<void> _pumpApp(
  WidgetTester tester,
  FakePasswordResetRepository repo,
  _Result result,
) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  final router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, _) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async {
                result.username = await context.push<String>(
                  '/forgot-password?username=ivan',
                );
                result.returned = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, state) => ForgotPasswordScreen(
          initialUsername: state.uri.queryParameters['username'] ?? '',
        ),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        passwordResetRepositoryProvider.overrideWithValue(repo),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light,
        locale: AppLocales.ru,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Future<void> _toCodeStep(
  WidgetTester tester,
  FakePasswordResetRepository repo,
  _Result result,
) async {
  await _pumpApp(tester, repo, result);
  await _tap(tester, _l10n.forgotSendCode);
}

Future<void> _toPasswordStep(
  WidgetTester tester,
  FakePasswordResetRepository repo,
  _Result result,
) async {
  await _toCodeStep(tester, repo, result);
  await tester.enterText(find.byType(TextFormField), '123456');
  await _tap(tester, _l10n.forgotConfirmCode);
}

/// Removes the app, so the countdown timer is cancelled with the screen's state.
Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
}

void main() {
  late FakePasswordResetRepository repo;
  late _Result result;

  setUp(() {
    repo = FakePasswordResetRepository();
    result = _Result();
  });

  group('step 1: login', () {
    testWidgets('is filled in from the login screen', (tester) async {
      await _pumpApp(tester, repo, result);

      expect(find.text('ivan'), findsOneWidget);
      expect(find.text(_l10n.forgotSendCode), findsOneWidget);
    });

    testWidgets('an empty login is not sent', (tester) async {
      await _pumpApp(tester, repo, result);

      await tester.enterText(find.byType(TextFormField), '   ');
      await _tap(tester, _l10n.forgotSendCode);

      expect(find.text(_l10n.validationUsernameRequired), findsOneWidget);
      expect(repo.calls, isEmpty);
    });

    testWidgets('sends the trimmed login and moves to the code step', (
      tester,
    ) async {
      await _pumpApp(tester, repo, result);

      await tester.enterText(find.byType(TextFormField), '  maria  ');
      await _tap(tester, _l10n.forgotSendCode);

      expect(repo.calls, ['send:maria']);
      expect(find.text(_l10n.forgotCodeLabel), findsOneWidget);
      expect(find.text(_l10n.forgotCodeSentTo('maria')), findsOneWidget);
      await _finish(tester);
    });

    testWidgets('a refused send stays on the step with a message', (
      tester,
    ) async {
      repo.sendError = const ApiException(
        kind: ApiErrorKind.tooManyRequests,
        statusCode: 429,
        serverMessage: 'RAW BACKEND TEXT',
      );
      await _pumpApp(tester, repo, result);

      await _tap(tester, _l10n.forgotSendCode);

      expect(find.text(_l10n.authErrorSendCodeTooOften), findsOneWidget);
      expect(find.text('RAW BACKEND TEXT'), findsNothing);
      expect(find.text(_l10n.forgotSendCode), findsOneWidget);
    });

    testWidgets('typing in username clears failure message', (tester) async {
      repo.sendError = const ApiException(
        kind: ApiErrorKind.tooManyRequests,
        statusCode: 429,
      );
      await _pumpApp(tester, repo, result);

      await _tap(tester, _l10n.forgotSendCode);
      expect(find.text(_l10n.authErrorSendCodeTooOften), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'maria');
      await tester.pumpAndSettle();
      expect(find.text(_l10n.authErrorSendCodeTooOften), findsNothing);
      await _finish(tester);
    });
  });

  group('step 2: code', () {
    testWidgets('counts down, then lets the person ask again', (tester) async {
      await _toCodeStep(tester, repo, result);
      expect(find.text(_l10n.forgotResendIn('1:00')), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      expect(find.text(_l10n.forgotResendIn('0:59')), findsOneWidget);
      final waiting = tester.widget<TextButton>(
        find.widgetWithText(TextButton, _l10n.forgotResendIn('0:59')),
      );
      expect(waiting.onPressed, isNull);

      await tester.pump(const Duration(seconds: 59));
      expect(find.text(_l10n.forgotResend), findsOneWidget);

      await tester.tap(find.text(_l10n.forgotResend));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(repo.calls, ['send:ivan', 'send:ivan']);
      expect(find.text(_l10n.forgotCodeResent), findsOneWidget);
      expect(find.text(_l10n.forgotResendIn('1:00')), findsOneWidget);
      await _finish(tester);
    });

    testWidgets('keeps digits only, six at most', (tester) async {
      await _toCodeStep(tester, repo, result);

      await tester.enterText(find.byType(TextFormField), 'ab12cd345678');

      expect(find.text('123456'), findsOneWidget);
      await _finish(tester);
    });

    testWidgets('a short code is not sent', (tester) async {
      await _toCodeStep(tester, repo, result);

      await tester.enterText(find.byType(TextFormField), '12');
      await _tap(tester, _l10n.forgotConfirmCode);

      expect(find.text(_l10n.validationOtpLength), findsOneWidget);
      expect(repo.calls, ['send:ivan']);
      await _finish(tester);
    });

    testWidgets('a wrong code shows an error and empties the field', (
      tester,
    ) async {
      await _toCodeStep(tester, repo, result);
      repo.verifyError = const ApiException(
        kind: ApiErrorKind.badRequest,
        statusCode: 400,
      );
      final played = recordSounds();

      await tester.enterText(find.byType(TextFormField), '000000');
      await _tap(tester, _l10n.forgotConfirmCode);
      expect(played, [AppSound.error]);

      expect(find.text(_l10n.authErrorCodeInvalid), findsOneWidget);
      expect(find.text('000000'), findsNothing);
      expect(find.text(_l10n.forgotCodeLabel), findsOneWidget);
      await _finish(tester);
    });

    testWidgets('"Done" pressed twice sends the code once and is no refusal', (
      tester,
    ) async {
      await _toCodeStep(tester, repo, result);
      final answer = Completer<void>();
      repo.beforeVerify = answer.future;
      final played = recordSounds();

      await tester.enterText(find.byType(TextFormField), '123456');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('123456'), findsOneWidget);
      expect(played, isEmpty);

      answer.complete();
      await tester.pumpAndSettle();
      expect(repo.calls.where((c) => c.startsWith('verify:')), hasLength(1));
      expect(find.text(_l10n.forgotNewPassword), findsOneWidget);
      expect(played, isEmpty);
      await _finish(tester);
    });

    testWidgets('a right code moves to the new password step', (tester) async {
      await _toPasswordStep(tester, repo, result);

      expect(repo.calls.last, 'verify:ivan:123456');
      expect(find.text(_l10n.forgotNewPassword), findsOneWidget);
      expect(find.text(_l10n.forgotConfirmPassword), findsOneWidget);
      await _finish(tester);
    });
  });

  group('step 3: new password', () {
    testWidgets('too short and not matching passwords are not sent', (
      tester,
    ) async {
      await _toPasswordStep(tester, repo, result);
      final fields = find.byType(TextFormField);

      await tester.enterText(fields.at(0), '123');
      await tester.enterText(fields.at(1), '123');
      await _tap(tester, _l10n.forgotSave);
      expect(find.text(_l10n.validationNewPasswordMin), findsOneWidget);

      await tester.enterText(fields.at(0), '1234567');
      await tester.enterText(fields.at(1), '1234567');
      await _tap(tester, _l10n.forgotSave);
      expect(find.text(_l10n.validationNewPasswordMin), findsOneWidget);

      await tester.enterText(fields.at(0), '12345678');
      await tester.enterText(fields.at(1), '87654321');
      await _tap(tester, _l10n.forgotSave);
      expect(find.text(_l10n.validationPasswordsMismatch), findsOneWidget);

      expect(repo.calls.where((c) => c.startsWith('reset:')), isEmpty);
      await _finish(tester);
    });

    testWidgets('success closes the screen, hands the login back and says so', (
      tester,
    ) async {
      await _toPasswordStep(tester, repo, result);
      final fields = find.byType(TextFormField);

      await tester.enterText(fields.at(0), 'secret12');
      await tester.enterText(fields.at(1), 'secret12');
      await tester.tap(find.text(_l10n.forgotSave));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(repo.calls.last, 'reset:token-1:secret12:secret12');
      expect(find.text('open'), findsOneWidget);
      expect(find.text(_l10n.forgotSuccess), findsOneWidget);
      expect(result.returned, isTrue);
      expect(result.username, 'ivan');
      await _finish(tester);
    });

    testWidgets('a dead reset token returns to step 1 with a message', (
      tester,
    ) async {
      await _toPasswordStep(tester, repo, result);
      repo.resetError = const ApiException(
        kind: ApiErrorKind.badRequest,
        statusCode: 400,
        code: AuthErrorCodes.resetTokenInvalid,
      );
      final fields = find.byType(TextFormField);

      await tester.enterText(fields.at(0), 'secret12');
      await tester.enterText(fields.at(1), 'secret12');
      await _tap(tester, _l10n.forgotSave);

      expect(find.text(_l10n.forgotSendCode), findsOneWidget);
      expect(find.text(_l10n.authErrorResetSessionExpired), findsOneWidget);
      expect(find.text('ivan'), findsOneWidget);
      await _finish(tester);
    });
  });

  group('going back', () {
    testWidgets('the back arrow goes one step back, then closes the screen', (
      tester,
    ) async {
      await _toCodeStep(tester, repo, result);

      await tester.tap(find.byIcon(LucideIcons.chevronLeft));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.forgotSendCode), findsOneWidget);
      expect(find.text('ivan'), findsOneWidget);
      expect(result.returned, isFalse);

      await tester.tap(find.byIcon(LucideIcons.chevronLeft));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
      expect(result.returned, isTrue);
      expect(result.username, isNull);
    });

    testWidgets('the system back button also goes one step back', (
      tester,
    ) async {
      await _toCodeStep(tester, repo, result);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text(_l10n.forgotSendCode), findsOneWidget);
      expect(result.returned, isFalse);
    });

    testWidgets('"back to login" closes the screen from the first step', (
      tester,
    ) async {
      await _pumpApp(tester, repo, result);

      await _tap(tester, _l10n.forgotBackToLogin);

      expect(find.text('open'), findsOneWidget);
      expect(result.returned, isTrue);
    });
  });
}
