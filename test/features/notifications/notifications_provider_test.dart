import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/notifications/data/notifications_repository.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/unread_notifications.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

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

  var _items = [_notice(3), _notice(2), _notice(1, isRead: true)];

  /// [count] unread ones, newest first.
  void fill(int count) =>
      _items = [for (var id = count; id > 0; id--) _notice(id)];

  void arrive(int id) => _items = [_notice(id), ..._items];
  final listCalls = <bool>[];
  var countCalls = 0;
  final markedRead = <int>[];
  var readAllCalls = 0;

  @override
  Future<PaginatedResponse<AppNotification>> page({
    required int pageNumber,
    required int pageSize,
    bool unreadOnly = false,
  }) async {
    listCalls.add(unreadOnly);
    final all = _items.where((n) => !unreadOnly || !n.isRead).toList();
    return PaginatedResponse(
      pageNumber: pageNumber,
      pageSize: pageSize,
      totalPages: (all.length / pageSize).ceil(),
      totalRecords: all.length,
      data: all.skip((pageNumber - 1) * pageSize).take(pageSize).toList(),
    );
  }

  @override
  Future<void> archive(int id) async => _items.removeWhere((n) => n.id == id);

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
      overrides: [
        notificationsRepositoryProvider.overrideWithValue(repo),
        currentUserProvider.overrideWithValue(
          const AuthUser(id: '1', fullName: 'Тест', role: Role.mentor),
        ),
      ],
    );
    addTearDown(container.dispose);
    // Both lists and the badge stay alive, as when the screen and the bell are shown.
    container
      ..listen(notificationsProvider(false), (_, _) {})
      ..listen(notificationsProvider(true), (_, _) {})
      ..listen(unreadNotificationsCountProvider, (_, _) {});
  });

  Future<List<AppNotification>> list(bool unreadOnly) async =>
      (await container.read(notificationsProvider(unreadOnly).future)).items;
  List<AppNotification> shownOn(bool unreadOnly) =>
      container.read(notificationsProvider(unreadOnly)).requireValue.items;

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
    final shown = shownOn(false);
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

    expect(ids(shownOn(true)), [2]);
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
    expect(await list(true), isEmpty);
    expect((await list(false)).every((n) => n.isRead), isTrue);
    expect(
      (await container.read(unreadNotificationsCountProvider.future)).total,
      0,
    );
  });

  test('readAll on the full list marks every row', () async {
    await list(false);

    await container.read(notificationsProvider(false).notifier).readAll();

    final shown = shownOn(false);
    expect(ids(shown), [3, 2, 1]);
    expect(shown.every((n) => n.isRead), isTrue);
    expect(await list(true), isEmpty);
  });

  group('page after page', () {
    /// The lists were loaded in `setUp`, before there was so much to show.
    void fill(int count) {
      repo.fill(count);
      container.invalidate(notificationsProvider);
    }

    test('older ones come with the next page', () async {
      fill(30);
      expect(await list(false), hasLength(12));

      final notifier = container.read(notificationsProvider(false).notifier);
      await notifier.loadMore();
      await notifier.loadMore();
      expect(ids(shownOn(false)), [for (var id = 30; id > 0; id--) id]);
      expect(
        container.read(notificationsProvider(false)).requireValue.hasNextPage,
        isFalse,
      );
    });

    test('one that has just come does not double a row', () async {
      fill(20);
      await list(false);
      repo.arrive(21);

      await container.read(notificationsProvider(false).notifier).loadMore();

      final shown = ids(shownOn(false));
      expect(shown.toSet(), hasLength(shown.length));
      expect(shown.last, 1);
    });

    test('reading on the unread tab skips nobody on the next page', () async {
      fill(20);
      final notifier = container.read(notificationsProvider(true).notifier);
      for (final item in (await list(true)).take(3)) {
        await notifier.markRead(item);
      }
      await notifier.loadMore();
      if (shownOn(true).length < 17) await notifier.loadMore();

      expect(ids(shownOn(true)), [for (var id = 17; id > 0; id--) id]);
    });
  });

  test('archive takes the row out of both lists and off the badge', () async {
    final all = await list(false);
    await list(true);
    await container.read(notificationsProvider(false).notifier).archive(all[0]);

    expect(ids(shownOn(false)), [2, 1]);
    expect(ids(await list(true)), [2]);
    expect(
      (await container.read(unreadNotificationsCountProvider.future)).total,
      1,
    );
  });
}
