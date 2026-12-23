import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/auth/auth_token_manager.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/router/app_router.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/features/notifications/data/devices_repository.dart';
import 'package:nizom_crm_mobile/features/notifications/data/notifications_repository.dart';
import 'package:nizom_crm_mobile/features/notifications/data/push_messaging.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/notification_destination.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/push_channels.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// `version` of `pubspec.yaml` as the installed app reports it (`1.0.0`), for the backend.
final appVersionProvider = FutureProvider<String>(
  (ref) async => (await PackageInfo.fromPlatform()).version,
);

/// Push for the whole app (`nizom-docs/tasks/2026-12-07-push-mobile.md`). Kept alive by the app's
/// root widget; it follows the sign-in and the language by itself.
final pushControllerProvider = Provider<PushController>((ref) {
  final controller = PushController(ref);
  ref
    ..listen(localeProvider, (_, _) => controller._onLanguageChanged())
    ..listen<AsyncValue<AuthSession?>>(
      authControllerProvider,
      controller._onAuthChanged,
    )
    ..onDispose(controller._dispose);
  unawaited(controller._start());
  return controller;
});

/// Registers this phone on the backend, keeps the Android channels named in the app's language,
/// shows a push that comes while the app is open, and opens the screen of a tapped push.
class PushController {
  PushController(this._ref);

  final Ref _ref;
  final _subscriptions = <StreamSubscription<Object?>>[];
  bool _disposed = false;

  /// A tapped push that waits for the sign-in (the app was starting or signed out).
  int? _pendingOpen;

  Future<void>? _syncing;
  bool _syncAgain = false;

  /// What this run of the app last registered (address, sign-in, language): the same again is
  /// not sent twice (a start and the sign-in read at start-up both ask).
  String? _registered;

  PushMessaging get _messaging => _ref.read(pushMessagingProvider);

  bool get _signedIn => _ref.read(authControllerProvider).value != null;

  AppLocalizations get _l10n =>
      lookupAppLocalizations(_ref.read(localeProvider));

  /// Every step on its own: a phone without Google services or a failing plugin loses that step,
  /// not the rest (and never the app's start).
  Future<void> _start() async {
    _subscriptions
      ..add(_messaging.tokenRefreshed.listen((_) => sync()))
      ..add(_messaging.foregroundMessages.listen(_showForeground))
      ..add(_messaging.openedNotifications.listen(open));
    await _createChannels();
    // Started with a saved sign-in: the auth state may have settled before this point.
    if (_disposed) return;
    if (_signedIn) unawaited(sync());
    final launch = await _guard(_messaging.takeLaunchNotification);
    if (launch != null && !_disposed) await open(launch);
  }

  Future<void> _createChannels() =>
      _guard(() => _messaging.createChannels(pushChannels(_l10n)));

  /// Runs a step of the phone's side of push; a failure is reported and gives `null`.
  static Future<T?> _guard<T>(Future<T> Function() step) async {
    try {
      return await step();
    } on Object catch (error, stackTrace) {
      unawaited(Sentry.captureException(error, stackTrace: stackTrace));
      return null;
    }
  }

  void _dispose() {
    _disposed = true;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
  }

  void _onAuthChanged(
    AsyncValue<AuthSession?>? previous,
    AsyncValue<AuthSession?> next,
  ) {
    final now = next.value;
    if (now == null) {
      if (!next.isLoading) _pendingOpen = null;
      return;
    }
    if (previous?.value != null) return;
    // A real sign-in (not the saved one read at start-up): ask about notifications again.
    if (previous is AsyncData<AuthSession?>) {
      unawaited(
        _ref.read(sharedPreferencesProvider).remove(_permissionAskedKey),
      );
    }
    // Signed in, or the saved sign-in was read at start-up: register, then a waiting tap.
    unawaited(sync());
    final pending = _pendingOpen;
    _pendingOpen = null;
    if (pending != null) unawaited(open(pending));
  }

  /// Set once the person answered our question about notifications in this sign-in.
  static const _permissionAskedKey = 'push_permission_asked';

  /// Android 13+ needs the person's yes, and our explanation was not shown in this sign-in yet.
  Future<bool> shouldAskPermission() async {
    if (_ref.read(sharedPreferencesProvider).getBool(_permissionAskedKey) ??
        false) {
      return false;
    }
    return await _guard(_messaging.needsPermission) ?? false;
  }

  /// The person answered the explanation: with [allow] the system question follows. Either way it
  /// is not shown again until the next sign-in; a refusal still keeps the phone registered, so
  /// turning notifications on later in the phone's settings is enough.
  Future<void> answerPermission({required bool allow}) async {
    await _ref
        .read(sharedPreferencesProvider)
        .setBool(_permissionAskedKey, true);
    if (allow) await _guard(_messaging.requestPermission);
  }

  void _onLanguageChanged() {
    unawaited(_createChannels());
    // Push texts come in the language of the registration.
    unawaited(sync());
  }

  /// Registers this phone with the current sign-in, FCM address and language. Called after a
  /// sign-in, at every start, on a new FCM address, a new language and a new password. Never
  /// blocks a screen: without a network it simply waits for the next start.
  Future<void> sync() {
    if (_syncing != null) {
      _syncAgain = true;
      return _syncing!;
    }
    return _syncing = _register().whenComplete(() {
      _syncing = null;
      if (_syncAgain && !_disposed) {
        _syncAgain = false;
        unawaited(sync());
      }
    });
  }

  Future<void> _register() async {
    try {
      if (!_signedIn) return;
      final refreshToken =
          (await _ref.read(authTokenManagerProvider).read())?.refreshToken;
      if (refreshToken == null || _disposed) return;
      final fcmToken = await _messaging.token();
      if (fcmToken == null || _disposed) return;
      final language = _ref.read(localeProvider).languageCode;
      final registration = '$fcmToken|$refreshToken|$language';
      if (registration == _registered) return;
      final appVersion = await _appVersion();
      await _ref
          .read(devicesRepositoryProvider)
          .register(
            fcmToken: fcmToken,
            refreshToken: refreshToken,
            language: language,
            appVersion: appVersion,
          );
      _registered = registration;
    } on ApiException catch (error, stackTrace) {
      // A 400 is a bug of the app; a dead sign-in (401) already went to the login screen through
      // the HTTP client; no network waits for the next start.
      if (error.statusCode == 400) {
        unawaited(Sentry.captureException(error, stackTrace: stackTrace));
      }
    } on Object catch (error, stackTrace) {
      // A plugin or the keystore failed: the next start tries again.
      unawaited(Sentry.captureException(error, stackTrace: stackTrace));
    }
  }

  /// The installed version; a failed read is not kept (it would stick for the whole session).
  Future<String> _appVersion() async {
    try {
      return await _ref.read(appVersionProvider.future);
    } on Object {
      _ref.invalidate(appVersionProvider);
      rethrow;
    }
  }

  void _showForeground(PushMessage message) {
    _ref.invalidate(unreadNotificationsCountProvider);
    // The list may be open and read far down: the new row comes to its top, the rest stays.
    for (final unreadOnly in const [false, true]) {
      final list = notificationsProvider(unreadOnly);
      if (_ref.read(list.exists)) {
        unawaited(_ref.read(list.notifier).addNewest());
      }
    }
    if (message.title == null && message.body == null) return;
    final channel = pushChannelFor(_l10n, message.channelId);
    unawaited(_guard(() => _messaging.show(message, channel)));
  }

  /// Opens the screen of the bell notification [notificationId] (a tapped push) and marks it
  /// read. Unknown, someone else's or unreachable: the list of notifications.
  Future<void> open(int notificationId) async {
    if (!_signedIn) {
      // Kept only while the saved sign-in is being read at start-up; a push tapped on the login
      // screen may be someone else's.
      if (_ref.read(authControllerProvider).isLoading) {
        _pendingOpen = notificationId;
      }
      return;
    }
    final repository = _ref.read(notificationsRepositoryProvider);
    var location = AppRoutes.notifications;
    try {
      final notification = await repository.byId(notificationId);
      location =
          notificationLocation(notification, _ref.read(currentRoleProvider)) ??
          location;
      await repository.markRead(notificationId);
    } on Object {
      // Unknown, someone else's, no network: shown as the list, there it can be read again.
    }
    if (_disposed) return;
    _refreshBell();
    // After the frame in which the sign-in redirect ran, so it does not send this back home.
    await WidgetsBinding.instance.endOfFrame;
    if (_disposed) return;
    final router = _ref.read(routerProvider);
    if (location == AppRoutes.notifications) {
      // Over the current screen: "back" returns to it.
      final top = router.routerDelegate.currentConfiguration.matches.lastOrNull;
      if (top?.matchedLocation != location) unawaited(router.push(location));
    } else {
      // Its section with the screens above it: "back" goes up through them.
      router.go(location);
    }
  }

  void _refreshBell() {
    _ref
      ..invalidate(unreadNotificationsCountProvider)
      ..invalidate(notificationsProvider);
  }
}
