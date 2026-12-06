import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/auth/domain/auth_error_codes.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_menu_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _l10n = AppLocalizationsRu();

/// The Nizom wordmark at the top of the screen. A new finder per call: a finder keeps what it
/// found until it is asked again.
Finder _logo() => find.image(const AssetImage('assets/brand/nizom_logo.png'));

/// The logo stands on a white tile in the dark theme (its navy letters would sink into the dark
/// surface).
bool _isWhiteTile(DecoratedBox box) {
  final decoration = box.decoration;
  return decoration is BoxDecoration && decoration.color == Colors.white;
}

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
  Size size = const Size(800, 1600),
  ThemeData? theme,
}) async {
  tester.view.physicalSize = size;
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
        theme: theme ?? AppTheme.light,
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

      // The label does not move or vanish once there is text; the placeholder is
      // still in the tree but fully transparent.
      expect(find.text(_l10n.authUsername), findsOneWidget);
      final placeholderOpacity = tester.widget<AnimatedOpacity>(
        find
            .ancestor(
              of: find.text(_l10n.authUsernamePlaceholder),
              matching: find.byType(AnimatedOpacity),
            )
            .first,
      );
      expect(placeholderOpacity.opacity, 0);
    });

    testWidgets('the language switch is one compact button', (tester) async {
      await _pumpLogin(tester);

      // Only the current language shows; the other two wait in the menu.
      expect(find.text('RU'), findsOneWidget);
      expect(find.text('TJ'), findsNothing);
      expect(find.text('EN'), findsNothing);
      expect(find.text('Тоҷикӣ'), findsNothing);
    });

    testWidgets('the menu lists three languages and applies the pick', (
      tester,
    ) async {
      await _pumpLogin(tester);

      await tester.tap(find.byType(LanguageMenuButton));
      await tester.pumpAndSettle();

      expect(find.text('Русский'), findsOneWidget);
      expect(find.text('Тоҷикӣ'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);

      await tester.tap(find.text('Тоҷикӣ'));
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(LoginScreen)),
      );
      expect(container.read(localeProvider).languageCode, 'tg');
      // The menu is closed again and the button shows the new language.
      expect(find.text('Русский'), findsNothing);
      expect(find.text('TJ'), findsOneWidget);
    });

    testWidgets('the language button sits at the top right, above the logo', (
      tester,
    ) async {
      await _pumpLogin(tester);

      final button = tester.getRect(find.byType(LanguageMenuButton));
      final field = tester.getRect(find.byType(AppTextField).first);
      final logo = tester.getRect(_logo());

      // On the right edge of the form column, a small pill and not a full-width panel.
      expect(button.right, closeTo(field.right, 0.01));
      expect(button.width, lessThan(field.width / 2));
      expect(button.bottom, lessThanOrEqualTo(logo.top));
    });

    testWidgets('the logo and the welcome line are centered above the form', (
      tester,
    ) async {
      await _pumpLogin(tester);

      final centerX = tester.getSize(find.byType(LoginScreen)).width / 2;
      final logo = tester.getRect(_logo());
      final welcome = tester.getRect(find.text(_l10n.authWelcome));
      final firstLabel = tester.getRect(find.text(_l10n.authUsername));

      expect(logo.center.dx, closeTo(centerX, 0.5));
      expect(welcome.center.dx, closeTo(centerX, 0.5));
      expect(logo.bottom, lessThanOrEqualTo(welcome.top));
      expect(welcome.bottom, lessThanOrEqualTo(firstLabel.top));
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

  group('screen sizes and themes', () {
    testWidgets('a very small phone scrolls instead of overflowing', (
      tester,
    ) async {
      final auth = await _pumpLogin(tester, size: const Size(320, 480));

      expect(tester.takeException(), isNull);

      await tester.enterText(find.byType(TextFormField).at(0), 'ivan');
      await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
      // The form is taller than the screen: the button is reached by scrolling.
      await tester.ensureVisible(find.text(_l10n.authSignIn));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.authSignIn));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(auth.logins, 1);
    });

    testWidgets('the dark theme keeps the logo on a transparent background', (
      tester,
    ) async {
      await _pumpLogin(tester, theme: AppTheme.dark);

      expect(tester.takeException(), isNull);
      final boxes = tester.widgetList<DecoratedBox>(
        find.ancestor(of: _logo(), matching: find.byType(DecoratedBox)),
      );
      expect(boxes.any(_isWhiteTile), isFalse);
    });
  });

  group('validation', () {
    testWidgets('an empty form is not sent', (tester) async {
      final auth = await _pumpLogin(tester);

      await _signIn(tester);

      // In Russian the placeholder and the error say the same words: two texts.
      expect(find.text(_l10n.validationUsernameRequired), findsNWidgets(2));
      expect(find.text(_l10n.validationPasswordRequired), findsOneWidget);
      expect(auth.logins, 0);
    });

    testWidgets('validation updates live after first submission attempt', (
      tester,
    ) async {
      await _pumpLogin(tester);

      await _signIn(tester);
      expect(find.text(_l10n.validationUsernameRequired), findsNWidgets(2));

      // Entering username immediately clears the username error live (only the placeholder remains)
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'ivan');
      await tester.pump();
      expect(find.text(_l10n.validationUsernameRequired), findsOneWidget);
      expect(find.text(_l10n.validationPasswordRequired), findsOneWidget);

      // Entering password immediately clears password error live
      await tester.enterText(fields.at(1), 'secret');
      await tester.pump();
      expect(find.text(_l10n.validationPasswordRequired), findsNothing);
    });

    testWidgets('typing clears backend login error', (tester) async {
      await _pumpLogin(
        tester,
        loginError: const ApiException(
          kind: ApiErrorKind.badRequest,
          statusCode: 400,
        ),
      );

      await _fillAndSignIn(tester);
      expect(find.text(_l10n.authLoginError), findsOneWidget);

      // Typing in username clears the error
      await tester.enterText(find.byType(TextFormField).at(0), 'new_username');
      await tester.pump();
      expect(find.text(_l10n.authLoginError), findsNothing);
    });

    testWidgets('password field has animated obscure toggle', (tester) async {
      await _pumpLogin(tester);

      expect(find.byIcon(LucideIcons.eye), findsOneWidget);
      await tester.tap(find.byIcon(LucideIcons.eye));
      await tester.pumpAndSettle();

      expect(find.byIcon(LucideIcons.eyeOff), findsOneWidget);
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
        find.widgetWithText(AppButton, _l10n.authForgotPassword),
        findsOneWidget,
      );
    });
  });

  group('rejected login or password', () {
    VoidCallback? onSignIn(WidgetTester tester) => tester
        .widget<AppButton>(find.widgetWithText(AppButton, _l10n.authSignIn))
        .onPressed;

    List<bool> marked(WidgetTester tester) => tester
        .widgetList<AppTextField>(find.byType(AppTextField))
        .map((field) => field.hasError)
        .toList();

    testWidgets(
      'both fields turn red and the button waits until one character is changed',
      (tester) async {
        final auth = await _pumpLogin(
          tester,
          loginError: const ApiException(
            kind: ApiErrorKind.badRequest,
            statusCode: 400,
          ),
        );
        expect(marked(tester), [false, false]);
        expect(onSignIn(tester), isNotNull);

        await _fillAndSignIn(tester);
        expect(auth.logins, 1);
        expect(find.text(_l10n.authLoginError), findsOneWidget);
        expect(marked(tester), [true, true]);
        expect(onSignIn(tester), isNull);

        // The same wrong values are not sent again (each try counts toward the lockout).
        await _signIn(tester);
        expect(auth.logins, 1);

        // One more character: the red and the message are gone, the button works again.
        await tester.enterText(find.byType(TextFormField).at(1), 'secret12');
        await tester.pump();
        expect(marked(tester), [false, false]);
        expect(find.text(_l10n.authLoginError), findsNothing);
        expect(onSignIn(tester), isNotNull);

        await _signIn(tester);
        expect(auth.logins, 2);
      },
    );

    testWidgets(
      'a failure that is not about the typed values (no network) keeps the button active for a retry',
      (tester) async {
        final auth = await _pumpLogin(
          tester,
          loginError: const ApiException(kind: ApiErrorKind.noConnection),
        );

        await _fillAndSignIn(tester);
        expect(find.text(_l10n.errorNoConnection), findsOneWidget);
        expect(marked(tester), [false, false]);
        expect(onSignIn(tester), isNotNull);

        await _signIn(tester);
        expect(auth.logins, 2);
      },
    );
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
