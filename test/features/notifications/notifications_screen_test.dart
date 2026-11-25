import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/notifications/data/notifications_repository.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/mentor_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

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

class _FakeRepo extends NotificationsRepository {
  _FakeRepo() : super(Dio());

  final read = <int>[];
  var readAllCalls = 0;

  @override
  Future<List<MentorNotification>> list({
    bool unreadOnly = false,
    int pageSize = 50,
  }) async => fixtureNotifications();

  @override
  Future<int> unreadCount() async => 1;

  @override
  Future<void> markRead(int id) async => read.add(id);

  @override
  Future<void> readAll() async => readAllCalls++;
}

Future<_FakeRepo> _pump(WidgetTester tester) async {
  final repo = _FakeRepo();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [notificationsRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const NotificationsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  test('unknown type is a plain notice, only "came in" opens a group', () {
    final items = fixtureNotifications();
    expect(items[0].groupToOpen, 20);
    expect(items[1].groupToOpen, isNull);
    expect(items[2].type, MentorNotificationType.other);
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

  testWidgets('the unread tab lists only unread ones', (tester) async {
    await _pump(tester);
    await tester.tap(find.text(_l10n.notificationsTabUnread));
    await tester.pumpAndSettle();
    expect(find.text('Сабина Юсупова покинула группу'), findsNothing);
    expect(find.text('Нигина Алиева переведена в вашу группу'), findsOneWidget);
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
