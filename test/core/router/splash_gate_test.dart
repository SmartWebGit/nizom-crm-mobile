import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/app.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/router/app_router.dart';
import 'package:nizom_crm_mobile/core/router/splash_done.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/screens/language_choice_screen.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:nizom_crm_mobile/features/splash/presentation/screens/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SignedOut extends AuthController {
  @override
  Future<AuthSession?> build() async => null;
}

void main() {
  testWidgets('waits for the logo, then opens the login', (tester) async {
    // The language was picked on an earlier launch.
    SharedPreferences.setMockInitialValues({'locale': 'ru'});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authControllerProvider.overrideWith(_SignedOut.new),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const NizomApp()),
    );
    await tester.pump();

    // The session is known (nobody is signed in), but the logo has not played yet.
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);

    container.read(splashDoneProvider.notifier).markDone();
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets(
    'on a new phone the language comes first, then the login in that language',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authControllerProvider.overrideWith(_SignedOut.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const NizomApp(),
        ),
      );
      container.read(splashDoneProvider.notifier).markDone();
      await tester.pumpAndSettle();

      expect(find.byType(LanguageChoiceScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);

      // A tap only tries the language on: the screen speaks it, nothing is saved yet.
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.text('Continue'), findsOneWidget);
      expect(prefs.getString('locale'), isNull);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(LanguageChoiceScreen), findsNothing);
      expect(prefs.getString('locale'), 'en');
    },
  );

  testWidgets('without a language, a link to the password reset opens the '
      'language choice first', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authControllerProvider.overrideWith(_SignedOut.new),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const NizomApp()),
    );
    container.read(splashDoneProvider.notifier).markDone();
    await tester.pumpAndSettle();

    container.read(routerProvider).go(AppRoutes.forgotPassword);
    await tester.pumpAndSettle();

    expect(find.byType(LanguageChoiceScreen), findsOneWidget);
  });

  testWidgets('with a saved language, the language choice leads to the login', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'locale': 'tg'});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authControllerProvider.overrideWith(_SignedOut.new),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const NizomApp()),
    );
    container.read(splashDoneProvider.notifier).markDone();
    await tester.pumpAndSettle();

    container.read(routerProvider).go(AppRoutes.language);
    await tester.pumpAndSettle();

    expect(find.byType(LanguageChoiceScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
