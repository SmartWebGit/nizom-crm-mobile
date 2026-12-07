import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The phone's side of push (Firebase Cloud Messaging and Android notification channels), behind
/// one interface: the app logic does not touch the plugins, and tests and a build without
/// Firebase use [NoPushMessaging].
final pushMessagingProvider = Provider<PushMessaging>(
  (ref) => const NoPushMessaging(),
);

/// A push that came while the app was open (Android does not show those by itself).
class PushMessage {
  const PushMessage({
    required this.channelId,
    this.notificationId,
    this.title,
    this.body,
  });

  /// The bell's notification (`data.notificationId`).
  final int? notificationId;
  final String? title;
  final String? body;

  /// The Android channel the backend chose (`android.notification.channel_id`).
  final String channelId;
}

/// One Android channel: its fixed id and its name in the app's language.
typedef PushChannel = ({String id, String name, bool important});

abstract interface class PushMessaging {
  /// Creates or renames the channels. Safe to repeat: Android only updates the names.
  Future<void> createChannels(List<PushChannel> channels);

  /// The address of this phone in FCM; `null` when there is none (no Google services, no network).
  Future<String?> token();

  /// FCM gave the phone a new address.
  Stream<void> get tokenRefreshed;

  /// Android 13+ has not been asked yet whether the app may show notifications.
  Future<bool> needsPermission();

  /// Shows the system question; `true` when notifications are allowed.
  Future<bool> requestPermission();

  /// Pushes that came while the app was on screen.
  Stream<PushMessage> get foregroundMessages;

  /// The bell notification of a push the person tapped while the app was running.
  Stream<int> get openedNotifications;

  /// The bell notification of the push that started the app, once; `null` for a normal start.
  Future<int?> takeLaunchNotification();

  /// Shows [message] the way Android shows a push when the app is closed.
  Future<void> show(PushMessage message, PushChannel channel);
}

/// No push at all: tests, and a phone where Firebase did not start.
class NoPushMessaging implements PushMessaging {
  const NoPushMessaging();

  @override
  Future<void> createChannels(List<PushChannel> channels) async {}

  @override
  Future<String?> token() async => null;

  @override
  Stream<void> get tokenRefreshed => const Stream.empty();

  @override
  Future<bool> needsPermission() async => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Stream<PushMessage> get foregroundMessages => const Stream.empty();

  @override
  Stream<int> get openedNotifications => const Stream.empty();

  @override
  Future<int?> takeLaunchNotification() async => null;

  @override
  Future<void> show(PushMessage message, PushChannel channel) async {}
}
