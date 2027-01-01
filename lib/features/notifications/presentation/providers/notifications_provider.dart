import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/features/notifications/data/notifications_repository.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/unread_notifications.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// Unread and unseen notifications: the badge on the bell of "Today" (unseen) and the
/// "Непрочитанные" tab (unread). Kept alive across tab switches so `TickerMode` pauses never drop
/// the badge to 0, and scoped to the signed-in user so switching accounts starts fresh.
final unreadNotificationsCountProvider = FutureProvider<UnreadNotifications>((
  ref,
) {
  final userId = ref.watch(currentUserProvider.select((user) => user?.id));
  if (userId == null) return Future.value(UnreadNotifications.none);
  return ref.watch(notificationsRepositoryProvider).unreadCount();
});

/// The person's notifications, newest first: all of them (`false`) or only unread ones (`true`).
/// The server filters, so the unread tab is not limited to the loaded pages of "all".
final notificationsProvider = AsyncNotifierProvider.autoDispose
    .family<NotificationsNotifier, PagedState<AppNotification>, bool>(
      NotificationsNotifier.new,
    );

class NotificationsNotifier extends PagedNotifier<AppNotification> {
  NotificationsNotifier(this.arg);

  /// `true`: only unread ones.
  final bool arg;

  @override
  Future<PagedState<AppNotification>> build() {
    ref.watch(notificationsRepositoryProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<AppNotification>> fetchPage(
    int pageNumber,
    int pageSize,
  ) => ref
      .read(notificationsRepositoryProvider)
      .page(unreadOnly: arg, pageNumber: pageNumber, pageSize: pageSize);

  /// A notice that has just come pushes the last ones to the next page.
  @override
  Object? idOf(AppNotification item) => item.id;

  /// Marks one as read on the server and on screen: the unread list drops it, the full list
  /// keeps it as read. The other list and the bell's badge reload.
  Future<void> markRead(AppNotification notification) async {
    if (notification.isRead) return;
    await ref.read(notificationsRepositoryProvider).markRead(notification.id);
    if (!ref.mounted) return;
    if (arg) {
      removeItems((item) => item.id == notification.id);
    } else {
      updateItems((item) => item.id == notification.id ? item.read() : item);
    }
    _refreshOthers();
  }

  Future<void> readAll() async {
    await ref.read(notificationsRepositoryProvider).readAll();
    if (!ref.mounted) return;
    if (arg) {
      ref.invalidateSelf();
    } else {
      updateItems((item) => item.read());
    }
    _refreshOthers();
  }

  /// Takes one out of both lists for good.
  Future<void> archive(AppNotification notification) async {
    await ref.read(notificationsRepositoryProvider).archive(notification.id);
    if (!ref.mounted) return;
    removeItems((item) => item.id == notification.id);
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
