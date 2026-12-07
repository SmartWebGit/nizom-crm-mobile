import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/notifications/data/notifications_repository.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/mentor_notification.dart';

/// Unread notifications, for the badge on the bell of "Today" and the "Непрочитанные" tab.
final unreadNotificationsCountProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(notificationsRepositoryProvider).unreadCount(),
);

/// The mentor's notifications, newest first: all of them (`false`) or only unread ones (`true`).
/// The server filters, so the unread tab is not limited to the newest page of "all".
final notificationsProvider = AsyncNotifierProvider.autoDispose
    .family<NotificationsNotifier, List<MentorNotification>, bool>(
      NotificationsNotifier.new,
    );

class NotificationsNotifier extends AsyncNotifier<List<MentorNotification>> {
  NotificationsNotifier(this.arg);

  /// `true`: only unread ones.
  final bool arg;

  @override
  Future<List<MentorNotification>> build() =>
      ref.watch(notificationsRepositoryProvider).list(unreadOnly: arg);

  /// Marks one as read on the server and on screen: the unread list drops it, the full list
  /// keeps it as read. The other list and the bell's badge reload.
  Future<void> markRead(MentorNotification notification) async {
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

  void _refreshOthers() {
    ref
      ..invalidate(notificationsProvider(!arg))
      ..invalidate(unreadNotificationsCountProvider);
  }
}
