import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/screens/profile_screen.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_header_skeleton.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _l10n = AppLocalizationsRu();

const _sampleProfile = UserProfile(
  id: 52,
  fullName: 'Бобоев Алишер',
  phoneNumber: '+992 93 123 45 67',
  role: Role.student,
  centerName: 'Nizom Academy',
);

class _FakeAuthController extends AuthController {
  int logouts = 0;

  @override
  Future<AuthSession?> build() async => null;

  @override
  Future<void> logout() async {
    logouts++;
  }
}

class _FakeUserRepository extends UserRepository {
  _FakeUserRepository({
    Future<UserProfile> Function()? onMe,
    this.changePasswordError,
  }) : _onMe = onMe ?? (() async => _sampleProfile),
       super(Dio());

  Future<UserProfile> Function() _onMe;
  final Object? changePasswordError;
  int meCalls = 0;
  int changePasswordCalls = 0;
  String? lastOldPassword;
  String? lastNewPassword;
  String? lastConfirmPassword;

  @override
  Future<UserProfile> me() {
    meCalls++;
    return _onMe();
  }

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    changePasswordCalls++;
    lastOldPassword = oldPassword;
    lastNewPassword = newPassword;
    lastConfirmPassword = confirmPassword;
    final error = changePasswordError;
    if (error != null) throw error;
  }
}

Future<
  ({
    _FakeAuthController auth,
    _FakeUserRepository repo,
    ProviderContainer container,
  })
>
_pumpProfile(
  WidgetTester tester, {
  _FakeUserRepository? repository,
  ThemeData? theme,
  Locale locale = AppLocales.ru,
  Size size = const Size(390, 844),
  bool isReadOnly = false,
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final auth = _FakeAuthController();
  final repo = repository ?? _FakeUserRepository();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authControllerProvider.overrideWith(() => auth),
        userRepositoryProvider.overrideWithValue(repo),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          final activeLocale = ref.watch(localeProvider);
          return MaterialApp(
            theme: theme ?? AppTheme.light,
            locale: locale != AppLocales.ru ? locale : activeLocale,
            supportedLocales: AppLocales.supported,
            localizationsDelegates: AppLocales.delegates,
            home: const Scaffold(body: ProfileScreen()),
          );
        },
      ),
    ),
  );

  final container = ProviderScope.containerOf(
    tester.element(find.byType(ProfileScreen)),
  );
  if (isReadOnly) {
    container.read(subscriptionProvider.notifier).setIsReadOnly(true);
  }
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return (auth: auth, repo: repo, container: container);
}

void main() {
  group('layout and data', () {
    testWidgets('shows header card, settings, menu rows and logout card', (
      tester,
    ) async {
      await _pumpProfile(tester);

      expect(find.text(_l10n.navProfile), findsOneWidget);
      expect(find.text('БА'), findsOneWidget);
      expect(find.text('Бобоев Алишер'), findsOneWidget);
      expect(find.text('Студент · ID 52'), findsOneWidget);
      expect(find.text('+992 93 123 45 67'), findsOneWidget);
      expect(find.byTooltip(_l10n.profileChangePhoto), findsOneWidget);

      expect(find.text(_l10n.language), findsOneWidget);
      expect(find.text(_l10n.theme), findsOneWidget);

      expect(find.text(_l10n.profileChangePassword), findsOneWidget);
      expect(find.text(_l10n.fieldCenter), findsOneWidget);
      expect(find.text('Nizom Academy'), findsOneWidget);
      expect(find.text(_l10n.profileSupport), findsOneWidget);
      expect(find.text(_l10n.profileAboutApp), findsOneWidget);
      expect(find.text('1.0.0'), findsOneWidget);

      expect(find.text(_l10n.logout), findsOneWidget);
    });

    testWidgets(
      'renders in dark theme and on all three locales without overflow',
      (tester) async {
        for (final locale in AppLocales.supported) {
          await _pumpProfile(
            tester,
            theme: AppTheme.dark,
            locale: locale,
            size: const Size(360, 740),
          );
          expect(tester.takeException(), isNull);
        }
      },
    );
  });

  group('states', () {
    testWidgets('shows skeleton while profile is loading', (tester) async {
      final completer = Completer<UserProfile>();
      await _pumpProfile(
        tester,
        repository: _FakeUserRepository(onMe: () => completer.future),
        settle: false,
      );

      expect(find.byType(ProfileHeaderSkeleton), findsOneWidget);
      expect(find.text(_l10n.language), findsOneWidget);

      completer.complete(_sampleProfile);
      await tester.pumpAndSettle();

      expect(find.byType(ProfileHeaderSkeleton), findsNothing);
      expect(find.text('Бобоев Алишер'), findsOneWidget);
    });

    testWidgets('shows ErrorState on failure and retries on tap', (
      tester,
    ) async {
      final repo = _FakeUserRepository(
        onMe: () async =>
            throw const ApiException(kind: ApiErrorKind.noConnection),
      );
      await _pumpProfile(tester, repository: repo);

      expect(find.text(_l10n.errorNoConnection), findsOneWidget);
      expect(find.text(_l10n.retry), findsOneWidget);

      repo._onMe = () async => _sampleProfile;
      await tester.tap(find.text(_l10n.retry));
      await tester.pumpAndSettle();

      expect(find.text('Бобоев Алишер'), findsOneWidget);
      expect(repo.meCalls, 2);
    });

    testWidgets('disables mutating actions when subscription is read-only', (
      tester,
    ) async {
      await _pumpProfile(tester, isReadOnly: true);

      await tester.tap(find.text(_l10n.profileChangePassword));
      await tester.pumpAndSettle();
      // Sheet does not open when read-only.
      expect(find.text(_l10n.changePasswordOld), findsNothing);
    });
  });

  group('settings and support', () {
    testWidgets('switches language and theme mode', (tester) async {
      final (:container, :auth, :repo) = await _pumpProfile(tester);
      expect(auth.logouts, 0);
      expect(repo.meCalls, 1);

      await tester.tap(find.text('TJ'));
      await tester.pumpAndSettle();
      expect(container.read(localeProvider).languageCode, 'tg');

      await tester.tap(find.text('RU'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(_l10n.themeDark));
      await tester.pumpAndSettle();
      expect(container.read(themeModeProvider), ThemeMode.dark);
    });

    testWidgets('tapping Support opens the help sheet', (tester) async {
      await _pumpProfile(tester);

      await tester.tap(find.text(_l10n.profileSupport));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.authNeedHelp), findsOneWidget);
      expect(find.text(_l10n.authHelpBody), findsOneWidget);
    });
  });

  group('change password', () {
    testWidgets('validates fields and submits new password', (tester) async {
      final (:repo, :auth, :container) = await _pumpProfile(tester);
      expect(auth.logouts, 0);
      expect(container.read(isReadOnlyProvider), isFalse);

      await tester.tap(find.text(_l10n.profileChangePassword));
      await tester.pumpAndSettle();

      // Empty submit shows validation errors.
      await tester.tap(find.text(_l10n.forgotSave));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.validationOldPasswordRequired), findsOneWidget);
      expect(find.text(_l10n.validationChangePasswordMin), findsOneWidget);
      expect(find.text(_l10n.validationPasswordsMismatch), findsOneWidget);
      expect(repo.changePasswordCalls, 0);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'old-pass');
      await tester.enterText(fields.at(1), 'new-password-8');
      await tester.enterText(fields.at(2), 'new-password-8');
      await tester.tap(find.text(_l10n.forgotSave));
      await tester.pumpAndSettle();

      expect(repo.changePasswordCalls, 1);
      expect(repo.lastOldPassword, 'old-pass');
      expect(repo.lastNewPassword, 'new-password-8');
      expect(repo.lastConfirmPassword, 'new-password-8');
      expect(find.text(_l10n.changePasswordSuccess), findsOneWidget);
    });

    testWidgets('shows localized error on API failure, never raw server text', (
      tester,
    ) async {
      final repo = _FakeUserRepository(
        changePasswordError: const ApiException(
          kind: ApiErrorKind.badRequest,
          statusCode: 400,
          serverMessage: 'RAW TAJIK SERVER MESSAGE',
        ),
      );
      await _pumpProfile(tester, repository: repo);

      await tester.tap(find.text(_l10n.profileChangePassword));
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'wrong-old');
      await tester.enterText(fields.at(1), 'new-password-8');
      await tester.enterText(fields.at(2), 'new-password-8');
      await tester.tap(find.text(_l10n.forgotSave));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.changePasswordError), findsOneWidget);
      expect(find.text('RAW TAJIK SERVER MESSAGE'), findsNothing);
    });
  });

  group('logout', () {
    testWidgets('asks for confirmation before logging out', (tester) async {
      final (:auth, :repo, :container) = await _pumpProfile(tester);
      expect(repo.meCalls, 1);
      expect(container.read(isReadOnlyProvider), isFalse);

      await tester.ensureVisible(find.text(_l10n.logout));
      await tester.tap(find.text(_l10n.logout));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.logoutConfirm), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, _l10n.logout));
      await tester.pumpAndSettle();

      expect(auth.logouts, 1);
    });
  });
}
