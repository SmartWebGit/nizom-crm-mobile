import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/notifications/data/notifications_repository.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/unread_notifications.dart';

/// Unread and unseen notifications: the badge on the bell of "Today" (unseen) and the
/// "Непрочитанные" tab (unread).
final unreadNotificationsCountProvider =
    FutureProvider.autoDispose<UnreadNotifications>(
      (ref) => ref.watch(notificationsRepositoryProvider).unreadCount(),
    );

/// The person's notifications, newest first: all of them (`false`) or only unread ones (`true`).
/// The server filters, so the unread tab is not limited to the newest page of "all".
final notificationsProvider = AsyncNotifierProvider.autoDispose
    .family<NotificationsNotifier, List<AppNotification>, bool>(
      NotificationsNotifier.new,
    );

class NotificationsNotifier extends AsyncNotifier<List<AppNotification>> {
  NotificationsNotifier(this.arg);

  /// `true`: only unread ones.
  final bool arg;

  @override
  Future<List<AppNotification>> build() =>
      ref.watch(notificationsRepositoryProvider).list(unreadOnly: arg);

  /// Marks one as read on the server and on screen: the unread list drops it, the full list
  /// keeps it as read. The other list and the bell's badge reload.
  Future<void> markRead(AppNotification notification) async {
    if (notification.isRead) return;
    await ref.read(notificationsRepositoryProvider).markRead(notification.id);
    final list = state.value;
    if (list != null) {
      state = AsyncData([
        for (final item in list)
          if (item.id != notification.id) item else if (!arg) item.read(),
      ]);
    }
    _refreshOthers();
  }

  Future<void> readAll() async {
    await ref.read(notificationsRepositoryProvider).readAll();
    final list = state.value;
    if (list != null) {
      state = AsyncData(
        arg ? const [] : [for (final item in list) item.read()],
      );
    }
    _refreshOthers();
  }

  /// The list is on screen: the bell's badge goes out (`POST /seen`), the rows stay unread. A
  /// failure only leaves the badge on: nothing to tell the person.
  Future<void> markSeen() async {
    try {
      await ref.read(notificationsRepositoryProvider).markSeen();
    } on Object {
      return;
    }
    if (ref.mounted) ref.invalidate(unreadNotificationsCountProvider);
  }

  void _refreshOthers() {
    ref
      ..invalidate(notificationsProvider(!arg))
      ..invalidate(unreadNotificationsCountProvider);
  }
}
