import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/auth/domain/auth_error_codes.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _l10n = AppLocalizationsRu();

/// Stands in for the real controller: no token storage, no network. `login` fails with the error
/// the test hands over, or succeeds.
class _FakeAuthController extends AuthController {
  _FakeAuthController(this.loginError);

  final Object? loginError;
  int logins = 0;

  @override
  Future<AuthSession?> build() async => null;

  @override
  Future<void> login({
    required String username,
    required String password,
  }) async {
    logins++;
    final error = loginError;
    if (error != null) throw error;
  }
}

Future<_FakeAuthController> _pumpLogin(
  WidgetTester tester, {
  Object? loginError,
}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final auth = _FakeAuthController(loginError);

  final router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => Scaffold(
          body: Column(
            children: [
              Text('forgot:${state.uri.queryParameters['username'] ?? ''}'),
              TextButton(
                onPressed: () => context.pop('maria'),
                child: const Text('done'),
              ),
            ],
          ),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authControllerProvider.overrideWith(() => auth),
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
  await tester.pumpAndSettle();
  return auth;
}

Future<void> _signIn(WidgetTester tester) async {
  await tester.tap(find.text(_l10n.authSignIn));
  await tester.pumpAndSettle();
}

Future<void> _fillAndSignIn(WidgetTester tester) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), 'ivan');
  await tester.enterText(fields.at(1), 'secret1');
  await _signIn(tester);
}

void main() {
  group('layout', () {
    testWidgets('shows the hints, the forgot link and the help link', (
      tester,
    ) async {
      await _pumpLogin(tester);

      expect(find.text(_l10n.authUsernameHint), findsOneWidget);
      expect(find.text(_l10n.authPasswordHint), findsOneWidget);
      expect(find.text(_l10n.authForgotPassword), findsOneWidget);
      expect(find.text(_l10n.authNeedHelp), findsOneWidget);
    });

    testWidgets('labels stay above the fields, placeholders sit inside', (
      tester,
    ) async {
      await _pumpLogin(tester);

      expect(find.text(_l10n.authUsername), findsOneWidget);
      expect(find.text(_l10n.authPassword), findsOneWidget);
      expect(find.text(_l10n.authUsernamePlaceholder), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'ivan');
      await tester.pump();

      // The label does not move or vanish once there is text; the placeholder does.
      expect(find.text(_l10n.authUsername), findsOneWidget);
      expect(find.text(_l10n.authUsernamePlaceholder), findsNothing);
    });

    testWidgets('the language switch shows a short code for each language', (
      tester,
    ) async {
      await _pumpLogin(tester);

      expect(find.text('RU'), findsOneWidget);
      expect(find.text('TJ'), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);

      await tester.tap(find.text('TJ'));
      await tester.pump();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(LoginScreen)),
      );
      expect(container.read(localeProvider).languageCode, 'tg');
    });

    testWidgets('"Need help?" opens a sheet that sends to the administrator', (
      tester,
    ) async {
      await _pumpLogin(tester);

      await tester.tap(find.text(_l10n.authNeedHelp));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.authHelpBody), findsOneWidget);
    });
  });

  group('validation', () {
    testWidgets('an empty form is not sent', (tester) async {
      final auth = await _pumpLogin(tester);

      await _signIn(tester);

      expect(find.text(_l10n.validationUsernameRequired), findsOneWidget);
      expect(find.text(_l10n.validationPasswordRequired), findsOneWidget);
      expect(auth.logins, 0);
    });
  });

  group('errors', () {
    testWidgets('a good login shows no error', (tester) async {
      final auth = await _pumpLogin(tester);

      await _fillAndSignIn(tester);

      expect(auth.logins, 1);
      expect(find.text(_l10n.authLoginError), findsNothing);
    });

    testWidgets(
      '400 and 404 say "wrong login or password", never the backend text',
      (tester) async {
        await _pumpLogin(
          tester,
          loginError: const ApiException(
            kind: ApiErrorKind.badRequest,
            statusCode: 400,
            serverMessage: 'RAW BACKEND TEXT',
          ),
        );

        await _fillAndSignIn(tester);

        expect(find.text(_l10n.authLoginError), findsOneWidget);
        expect(find.text('RAW BACKEND TEXT'), findsNothing);
      },
    );

    testWidgets('403 says the account is disabled', (tester) async {
      await _pumpLogin(
        tester,
        loginError: const ApiException(
          kind: ApiErrorKind.forbidden,
          statusCode: 403,
        ),
      );

      await _fillAndSignIn(tester);

      expect(find.text(_l10n.authErrorAccountInactive), findsOneWidget);
    });

    testWidgets('429 without a code says "too many attempts"', (tester) async {
      await _pumpLogin(
        tester,
        loginError: const ApiException(
          kind: ApiErrorKind.tooManyRequests,
          statusCode: 429,
        ),
      );

      await _fillAndSignIn(tester);

      expect(find.text(_l10n.authErrorTooManyRequests), findsOneWidget);
    });

    testWidgets('no network says so', (tester) async {
      await _pumpLogin(
        tester,
        loginError: const ApiException(kind: ApiErrorKind.noConnection),
      );

      await _fillAndSignIn(tester);

      expect(find.text(_l10n.errorNoConnection), findsOneWidget);
    });

    testWidgets('a lockout says so and highlights "Forgot password?"', (
      tester,
    ) async {
      await _pumpLogin(
        tester,
        loginError: const ApiException(
          kind: ApiErrorKind.tooManyRequests,
          statusCode: 429,
          code: AuthErrorCodes.accountLockedOut,
          serverMessage: 'RAW BACKEND TEXT',
        ),
      );
      expect(
        find.widgetWithText(TextButton, _l10n.authForgotPassword),
        findsOneWidget,
      );

      await _fillAndSignIn(tester);

      expect(find.text(_l10n.authErrorAccountLocked), findsOneWidget);
      expect(find.text('RAW BACKEND TEXT'), findsNothing);
      expect(
        find.widgetWithText(FilledButton, _l10n.authForgotPassword),
        findsOneWidget,
      );
    });
  });

  group('forgot password', () {
    testWidgets('opens with the login typed so far', (tester) async {
      await _pumpLogin(tester);

      await tester.enterText(find.byType(TextFormField).at(0), 'ivan');
      await tester.tap(find.text(_l10n.authForgotPassword));
      await tester.pumpAndSettle();

      expect(find.text('forgot:ivan'), findsOneWidget);
    });

    testWidgets('opens empty when nothing is typed', (tester) async {
      await _pumpLogin(tester);

      await tester.tap(find.text(_l10n.authForgotPassword));
      await tester.pumpAndSettle();

      expect(find.text('forgot:'), findsOneWidget);
    });

    testWidgets('fills in the login handed back after a reset', (tester) async {
      await _pumpLogin(tester);
      await tester.enterText(find.byType(TextFormField).at(0), 'ivan');
      await tester.enterText(find.byType(TextFormField).at(1), 'old-secret');

      await tester.tap(find.text(_l10n.authForgotPassword));
      await tester.pumpAndSettle();
      await tester.tap(find.text('done'));
      await tester.pumpAndSettle();

      expect(find.text('maria'), findsOneWidget);
      expect(find.text('old-secret'), findsNothing);
    });
  });
}
