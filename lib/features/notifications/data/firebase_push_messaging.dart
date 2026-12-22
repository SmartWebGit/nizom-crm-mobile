import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/notifications/data/push_messaging.dart';
import 'package:nizom_crm_mobile/firebase_options.dart';

/// A push for a closed or hidden app. Nothing to do: the message carries `notification` and
/// `channel_id`, so Android shows it by itself. Must stay a top-level function (FCM runs it in a
/// separate isolate).
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

/// Push through Firebase Cloud Messaging; channels and the pop-up for an open app through
/// `flutter_local_notifications` (`nizom-docs/tasks/2026-12-07-push-mobile.md`).
class FirebasePushMessaging implements PushMessaging {
  FirebasePushMessaging._();

  /// Starts Firebase; `null` when it cannot (the app then simply has no push).
  static Future<FirebasePushMessaging?> start() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
      final messaging = FirebasePushMessaging._();
      await messaging._local.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings(_icon),
        ),
        onDidReceiveNotificationResponse: (response) {
          final id = looseInt(response.payload);
          if (id != null) messaging._taps.add(id);
        },
      );
      FirebaseMessaging.onMessageOpenedApp.listen((push) {
        final id = looseInt(push.data['notificationId']);
        if (id != null) messaging._taps.add(id);
      });
      return messaging;
    } on Object {
      return null;
    }
  }

  /// `res/drawable/ic_notification.xml`.
  static const _icon = '@drawable/ic_notification';

  /// `res/raw/push.wav`, the same instrument as the sounds inside the app. Android remembers the
  /// sound of a channel when the channel is made: an app that is already installed keeps the old one.
  static const _sound = RawResourceAndroidNotificationSound('push');

  final _local = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<int>.broadcast();
  FirebaseMessaging get _fcm => FirebaseMessaging.instance;

  AndroidFlutterLocalNotificationsPlugin? get _android => _local
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> createChannels(List<PushChannel> channels) async {
    final android = _android;
    if (android == null) return;
    for (final channel in channels) {
      await android.createNotificationChannel(
        AndroidNotificationChannel(
          channel.id,
          channel.name,
          sound: _sound,
          importance: channel.important
              ? Importance.high
              : Importance.defaultImportance,
        ),
      );
    }
  }

  // The registration token (`registrationKind: 1`). firebase_messaging 17 marks it deprecated in
  // favour of the Firebase Installation ID (`register()` / `onRegistered`), which the backend
  // accepts only later (`registrationKind: 2`, "на будущее" in `nizom-docs/api/push.md`).
  @override
  Future<String?> token() async {
    try {
      // ignore: deprecated_member_use
      return await _fcm.getToken();
    } on Object {
      // No Google services or no network: try again on the next start.
      return null;
    }
  }

  @override
  // ignore: deprecated_member_use
  Stream<void> get tokenRefreshed => _fcm.onTokenRefresh;

  // The methods below may throw on a phone without Google services: `PushController` guards
  // every call.
  @override
  Future<bool> needsPermission() async {
    final settings = await _fcm.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.notDetermined;
  }

  @override
  Future<bool> requestPermission() async {
    final settings = await _fcm.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  @override
  Stream<PushMessage> get foregroundMessages =>
      FirebaseMessaging.onMessage.map(_message);

  /// Taps on a push (app running in the background) and on our own pop-up, in one stream.
  @override
  Stream<int> get openedNotifications => _taps.stream;

  @override
  Future<int?> takeLaunchNotification() async {
    final push = await _fcm.getInitialMessage();
    if (push != null) return looseInt(push.data['notificationId']);
    final local = await _local.getNotificationAppLaunchDetails();
    if (local?.didNotificationLaunchApp ?? false) {
      return looseInt(local?.notificationResponse?.payload);
    }
    return null;
  }

  @override
  Future<void> show(PushMessage message, PushChannel channel) {
    return _local.show(
      // One row per bell notification: a repeat replaces it instead of adding a second one.
      id: message.notificationId ?? message.hashCode,
      title: message.title,
      body: message.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          icon: _icon,
          sound: _sound,
          importance: channel.important
              ? Importance.high
              : Importance.defaultImportance,
          priority: channel.important
              ? Priority.high
              : Priority.defaultPriority,
        ),
      ),
      payload: message.notificationId?.toString(),
    );
  }

  static PushMessage _message(RemoteMessage message) => PushMessage(
    notificationId: looseInt(message.data['notificationId']),
    title: message.notification?.title,
    body: message.notification?.body,
    channelId: message.notification?.android?.channelId ?? 'system',
  );
}
