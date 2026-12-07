import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/notifications/data/notifications_repository.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/notification_category.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/notification_destination.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/unread_notifications.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

List<AppNotification> fixtureNotifications() => [
  AppNotification.fromJson({
    'id': 42,
    'type': 'StudentTransferredIn',
    'category': 'Academic',
    'priority': 'Normal',
    'title': 'Нигина Алиева переведена в вашу группу',
    'body': 'Из группы «Английский A2» с 25 ноября',
    'data': {
      'entityType': 'Student',
      'entityId': 9,
      'extra': {'sourceGroupId': '11', 'targetGroupId': '20'},
    },
    'isRead': false,
    'centerName': 'Сино',
    'createdAt': '2026-11-25T04:12:00Z',
  }),
  AppNotification.fromJson({
    'id': 40,
    'type': 'StudentTransferredOut',
    'category': 'Academic',
    'title': 'Сабина Юсупова покинула группу',
    'body': 'Причина: переезд',
    'data': {
      'entityType': 'Student',
      'entityId': 8,
      'extra': {'sourceGroupId': '20', 'targetGroupId': '31'},
    },
    'isRead': true,
    'createdAt': '2026-11-22T06:02:44Z',
  }),
  AppNotification.fromJson({'id': 7, 'type': 'Something', 'isRead': true}),
];

/// Keeps the read marks like the server does and filters `unreadOnly` on its side.
class _FakeRepo extends NotificationsRepository {
  _FakeRepo() : super(Dio());

  final read = <int>[];
  final unreadOnlyCalls = <bool>[];
  var readAllCalls = 0;
  var seenCalls = 0;

  List<AppNotification> get _items => [
    for (final item in fixtureNotifications())
      read.contains(item.id) || readAllCalls > 0 ? item.read() : item,
  ];

  @override
  Future<List<AppNotification>> list({
    bool unreadOnly = false,
    int pageSize = 50,
  }) async {
    unreadOnlyCalls.add(unreadOnly);
    return unreadOnly ? _items.where((item) => !item.isRead).toList() : _items;
  }

  @override
  Future<UnreadNotifications> unreadCount() async {
    final total = _items.where((item) => !item.isRead).length;
    return UnreadNotifications(total: total, unseen: seenCalls > 0 ? 0 : total);
  }

  @override
  Future<void> markSeen() async => seenCalls++;

  @override
  Future<void> markRead(int id) async => read.add(id);

  @override
  Future<void> readAll() async => readAllCalls++;
}

Future<_FakeRepo> _pump(WidgetTester tester) async {
  final repo = _FakeRepo();
  await pumpApp(
    tester,
    const NotificationsScreen(),
    overrides: [notificationsRepositoryProvider.overrideWithValue(repo)],
    scaffold: false,
  );
  return repo;
}

void main() {
  test(
    'unknown type and category are a plain notice; only "came in" leads on',
    () {
      final items = fixtureNotifications();
      expect(notificationLocation(items[0]), '/groups/20');
      expect(notificationLocation(items[1]), isNull);
      expect(notificationLocation(items[2]), isNull);
      expect(items[2].category, NotificationCategory.system);
      expect(items[0].category, NotificationCategory.academic);
    },
  );

  test('text is trimmed, a blank center is none, read() keeps the rest', () {
    final item = AppNotification.fromJson({
      'id': 5,
      'type': 'StudentTransferredIn',
      'priority': 'High',
      'title': ' Новый ученик ',
      'body': ' Али перешёл ',
      'centerName': '  ',
      'data': {
        'entityType': 'Student',
        'entityId': '9',
        'extra': {'targetGroupId': 20},
      },
    });
    expect(item.title, 'Новый ученик');
    expect(item.body, 'Али перешёл');
    expect(item.centerName, isNull);
    expect(item.isHigh, isTrue);
    expect(item.isRead, isFalse);
    expect(item.link?.entityId, 9);
    expect(item.link?.extra, {'targetGroupId': '20'});
    expect(item.read(), item.copyWith(isRead: true));
    expect(notificationLocation(item.read()), '/groups/20');
  });

  testWidgets('opening the list clears the badge, the rows stay unread', (
    tester,
  ) async {
    final repo = await _pump(tester);
    expect(repo.seenCalls, 1);
    expect(repo.read, isEmpty);
  });

  testWidgets('shows the rows, the unread counter and "Read all"', (
    tester,
  ) async {
    final repo = await _pump(tester);
    expect(find.text('Нигина Алиева переведена в вашу группу'), findsOneWidget);
    expect(find.text(_l10n.notificationsTabUnread), findsOneWidget);

    await tester.tap(find.text(_l10n.notificationsReadAll));
    await tester.pumpAndSettle();
    expect(repo.readAllCalls, 1);
    // Nothing unread is left: the button goes away.
    expect(find.text(_l10n.notificationsReadAll), findsNothing);
  });

  testWidgets('the unread tab asks the server for unread ones only', (
    tester,
  ) async {
    final repo = await _pump(tester);
    await tester.tap(find.text(_l10n.notificationsTabUnread));
    await tester.pumpAndSettle();
    expect(repo.unreadOnlyCalls, [false, true]);
    expect(find.text('Сабина Юсупова покинула группу'), findsNothing);
    expect(find.text('Нигина Алиева переведена в вашу группу'), findsOneWidget);
  });

  testWidgets('"Read all" on the unread tab empties it', (tester) async {
    final repo = await _pump(tester);
    await tester.tap(find.text(_l10n.notificationsTabUnread));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.notificationsReadAll));
    await tester.pumpAndSettle();
    expect(repo.readAllCalls, 1);
    expect(find.text(_l10n.notificationsEmptyUnread), findsOneWidget);
    expect(find.text(_l10n.notificationsReadAll), findsNothing);
  });

  testWidgets('a tap on a "left" notice marks it read and stays', (
    tester,
  ) async {
    final repo = await _pump(tester);
    await tester.tap(find.text('Сабина Юсупова покинула группу'));
    await tester.pumpAndSettle();
    // Already read: no request.
    expect(repo.read, isEmpty);
    expect(find.byType(NotificationsScreen), findsOneWidget);
  });
}
