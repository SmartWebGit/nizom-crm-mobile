import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/notifications/data/notifications_repository.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/mentor_notification.dart';

/// Unread notifications, for the badge on the bell of "Today".
final unreadNotificationsCountProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(notificationsRepositoryProvider).unreadCount(),
);

/// All notifications of the mentor, newest first. Marking read updates the list in place.
final notificationsProvider =
    AsyncNotifierProvider.autoDispose<
      NotificationsNotifier,
      List<MentorNotification>
    >(NotificationsNotifier.new);

class NotificationsNotifier
    extends AutoDisposeAsyncNotifier<List<MentorNotification>> {
  @override
  Future<List<MentorNotification>> build() =>
      ref.watch(notificationsRepositoryProvider).list();

  /// Marks one as read on the server and on screen; the bell's badge follows.
  Future<void> markRead(MentorNotification notification) async {
    if (notification.isRead) return;
    await ref.read(notificationsRepositoryProvider).markRead(notification.id);
    final list = state.valueOrNull;
    if (list != null) {
      state = AsyncData([
        for (final item in list)
          item.id == notification.id ? item.read() : item,
      ]);
    }
    ref.invalidate(unreadNotificationsCountProvider);
  }

  Future<void> readAll() async {
    await ref.read(notificationsRepositoryProvider).readAll();
    final list = state.valueOrNull;
    if (list != null) {
      state = AsyncData([for (final item in list) item.read()]);
    }
    ref.invalidate(unreadNotificationsCountProvider);
  }
}
