import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/notifications/data/notifications_repository.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/unread_notifications.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';

AppNotification _notice(int id, {bool isRead = false}) =>
    AppNotification.fromJson({
      'id': id,
      'type': 'StudentTransferredIn',
      'title': 'Notice $id',
      'body': 'Text',
      'isRead': isRead,
    });

/// Keeps the read marks like the server does and counts the loads, so a test can see what reloaded.
class _FakeRepo extends NotificationsRepository {
  _FakeRepo() : super(Dio());

  final _items = [_notice(3), _notice(2), _notice(1, isRead: true)];
  final listCalls = <bool>[];
  var countCalls = 0;
  final markedRead = <int>[];
  var readAllCalls = 0;

  @override
  Future<List<AppNotification>> list({
    bool unreadOnly = false,
    int pageSize = 50,
  }) async {
    listCalls.add(unreadOnly);
    return unreadOnly ? _items.where((n) => !n.isRead).toList() : [..._items];
  }

  @override
  Future<UnreadNotifications> unreadCount() async {
    countCalls++;
    final total = _items.where((n) => !n.isRead).length;
    return UnreadNotifications(total: total, unseen: total);
  }

  @override
  Future<void> markRead(int id) async {
    markedRead.add(id);
    final i = _items.indexWhere((n) => n.id == id);
    _items[i] = _items[i].read();
  }

  @override
  Future<void> readAll() async {
    readAllCalls++;
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].read();
    }
  }
}

void main() {
  late _FakeRepo repo;
  late ProviderContainer container;

  setUp(() {
    repo = _FakeRepo();
    container = ProviderContainer(
      overrides: [notificationsRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    // Both lists and the badge stay alive, as when the screen and the bell are shown.
    container
      ..listen(notificationsProvider(false), (_, _) {})
      ..listen(notificationsProvider(true), (_, _) {})
      ..listen(unreadNotificationsCountProvider, (_, _) {});
  });

  Future<List<AppNotification>> list(bool unreadOnly) =>
      container.read(notificationsProvider(unreadOnly).future);

  List<int> ids(List<AppNotification> items) => [for (final n in items) n.id];

  test('the server filters unread, the app does not', () async {
    expect(ids(await list(false)), [3, 2, 1]);
    expect(ids(await list(true)), [3, 2]);
    expect(repo.listCalls, containsAll([false, true]));
  });

  test('markRead on the full list keeps the row as read', () async {
    final all = await list(false);
    await list(true);
    await container.read(unreadNotificationsCountProvider.future);
    repo.listCalls.clear();
    repo.countCalls = 0;

    await container
        .read(notificationsProvider(false).notifier)
        .markRead(all.first);

    expect(repo.markedRead, [3]);
    final shown = container.read(notificationsProvider(false)).requireValue;
    expect(ids(shown), [3, 2, 1]);
    expect(shown.first.isRead, isTrue);
    // The other tab and the badge reload from the server; this list does not.
    expect(ids(await list(true)), [2]);
    expect(
      (await container.read(unreadNotificationsCountProvider.future)).total,
      1,
    );
    expect(repo.listCalls, [true]);
    expect(repo.countCalls, 1);
  });

  test('markRead on the unread list drops the row', () async {
    final unread = await list(true);
    await list(false);
    repo.listCalls.clear();

    await container
        .read(notificationsProvider(true).notifier)
        .markRead(unread.first);

    expect(ids(container.read(notificationsProvider(true)).requireValue), [2]);
    final all = await list(false);
    expect(all.firstWhere((n) => n.id == 3).isRead, isTrue);
    expect(repo.listCalls, [false]);
  });

  test('markRead on a read notice does nothing', () async {
    final all = await list(false);
    repo.listCalls.clear();

    await container
        .read(notificationsProvider(false).notifier)
        .markRead(all.last);

    expect(repo.markedRead, isEmpty);
    expect(repo.listCalls, isEmpty);
  });

  test('readAll empties the unread list and marks the full one', () async {
    await list(false);
    await list(true);

    await container.read(notificationsProvider(true).notifier).readAll();

    expect(repo.readAllCalls, 1);
    expect(container.read(notificationsProvider(true)).requireValue, isEmpty);
    expect((await list(false)).every((n) => n.isRead), isTrue);
    expect(
      (await container.read(unreadNotificationsCountProvider.future)).total,
      0,
    );
  });

  test('readAll on the full list marks every row', () async {
    await list(false);

    await container.read(notificationsProvider(false).notifier).readAll();

    final shown = container.read(notificationsProvider(false)).requireValue;
    expect(ids(shown), [3, 2, 1]);
    expect(shown.every((n) => n.isRead), isTrue);
    expect(await list(true), isEmpty);
  });
}
