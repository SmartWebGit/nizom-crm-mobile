import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/notifications/data/notifications_repository.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/mentor_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

List<MentorNotification> fixtureNotifications() => [
  MentorNotification.fromJson({
    'id': 42,
    'type': 'StudentTransferredIn',
    'title': 'Нигина Алиева переведена в вашу группу',
    'message': 'Из группы «Английский A2» с 25 ноября',
    'targetGroupId': 20,
    'isRead': false,
    'centerName': 'Сино',
    'createdAt': '2026-11-25T04:12:00Z',
  }),
  MentorNotification.fromJson({
    'id': 40,
    'type': 'StudentTransferredOut',
    'title': 'Сабина Юсупова покинула группу',
    'message': 'Причина: переезд',
    'isRead': true,
    'createdAt': '2026-11-22T06:02:44Z',
  }),
  MentorNotification.fromJson({'id': 7, 'type': 'Something', 'isRead': true}),
];

/// Keeps the read marks like the server does and filters `unreadOnly` on its side.
class _FakeRepo extends NotificationsRepository {
  _FakeRepo() : super(Dio());

  final read = <int>[];
  final unreadOnlyCalls = <bool>[];
  var readAllCalls = 0;

  List<MentorNotification> get _items => [
    for (final item in fixtureNotifications())
      read.contains(item.id) || readAllCalls > 0 ? item.read() : item,
  ];

  @override
  Future<List<MentorNotification>> list({
    bool unreadOnly = false,
    int pageSize = 50,
  }) async {
    unreadOnlyCalls.add(unreadOnly);
    return unreadOnly ? _items.where((item) => !item.isRead).toList() : _items;
  }

  @override
  Future<int> unreadCount() async =>
      _items.where((item) => !item.isRead).length;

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
  test('unknown type is a plain notice, only "came in" opens a group', () {
    final items = fixtureNotifications();
    expect(items[0].groupToOpen, 20);
    expect(items[1].groupToOpen, isNull);
    expect(items[2].type, MentorNotificationType.other);
  });

  test('text is trimmed, a blank center is none, read() keeps the rest', () {
    final item = MentorNotification.fromJson({
      'id': 5,
      'type': 'StudentTransferredIn',
      'title': ' Новый ученик ',
      'message': ' Али перешёл ',
      'centerName': '  ',
      'targetGroupId': 20,
    });
    expect(item.title, 'Новый ученик');
    expect(item.message, 'Али перешёл');
    expect(item.centerName, isNull);
    expect(item.isRead, isFalse);
    expect(item.read(), item.copyWith(isRead: true));
    expect(item.read().groupToOpen, 20);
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
