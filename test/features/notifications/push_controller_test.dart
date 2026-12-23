import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/auth/auth_token_manager.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/router/app_router.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/features/notifications/data/devices_repository.dart';
import 'package:nizom_crm_mobile/features/notifications/data/notifications_repository.dart';
import 'package:nizom_crm_mobile/features/notifications/data/push_messaging.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/unread_notifications.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/push_controller.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_token_storage.dart';

class _SignedIn extends AuthController {
  @override
  Future<AuthSession?> build() async => const AuthSession(
    token: 'token',
    user: AuthUser(id: '1', fullName: 'Test Mentor', role: Role.mentor),
  );
}

/// What the phone side did, and buttons to make FCM "send" something.
class _FakeMessaging implements PushMessaging {
  final channelNames = <List<String>>[];
  final shown = <(PushMessage, PushChannel)>[];
  final foreground = StreamController<PushMessage>.broadcast();
  final opened = StreamController<int>.broadcast();
  final refreshed = StreamController<void>.broadcast();
  int? launch;
  bool undecided = true;

  /// The plugin fails as on a phone without Google services.
  bool broken = false;
  var permissionRequests = 0;

  @override
  Future<void> createChannels(List<PushChannel> channels) async {
    if (broken) throw StateError('no Google services');
    channelNames.add([for (final c in channels) c.name]);
  }

  String fcm = 'fcm-1';

  @override
  Future<String?> token() async => fcm;

  @override
  Stream<void> get tokenRefreshed => refreshed.stream;

  @override
  Future<bool> needsPermission() async {
    if (broken) throw StateError('no Google services');
    return undecided;
  }

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return true;
  }

  @override
  Stream<PushMessage> get foregroundMessages => foreground.stream;

  @override
  Stream<int> get openedNotifications => opened.stream;

  @override
  Future<int?> takeLaunchNotification() async {
    if (broken) throw StateError('no Google services');
    final id = launch;
    launch = null;
    return id;
  }

  @override
  Future<void> show(PushMessage message, PushChannel channel) async =>
      shown.add((message, channel));
}

class _FakeDevices extends DevicesRepository {
  _FakeDevices() : super(Dio());

  final calls = <Map<String, String>>[];

  @override
  Future<int> register({
    required String fcmToken,
    required String refreshToken,
    required String language,
    required String appVersion,
  }) async {
    calls.add({
      'fcm': fcmToken,
      'refresh': refreshToken,
      'language': language,
      'version': appVersion,
    });
    return 381;
  }
}

class _FakeNotifications extends NotificationsRepository {
  _FakeNotifications() : super(Dio());

  final read = <int>[];

  @override
  Future<AppNotification> byId(int id) async {
    if (id != 1542) throw const ApiException(kind: ApiErrorKind.notFound);
    return AppNotification.fromJson({
      'id': 1542,
      'type': NotificationTypes.lessonCancelled,
      'category': 'Academic',
      'title': 'Урок отменён',
      'body': 'Урок в группе «Математика 5А» отменён.',
      'data': {
        'entityType': 'Lesson',
        'entityId': 9031,
        'extra': {'groupId': '12', 'date': '2026-12-12'},
      },
    });
  }

  @override
  Future<void> markRead(int id) async => read.add(id);

  /// The newest notice; older ones have smaller ids, two pages of them.
  var newest = 24;

  @override
  Future<PaginatedResponse<AppNotification>> page({
    required int pageNumber,
    required int pageSize,
    bool unreadOnly = false,
  }) async => PaginatedResponse(
    pageNumber: pageNumber,
    pageSize: pageSize,
    totalPages: 2,
    totalRecords: newest,
    data: [
      for (var i = 0; i < pageSize; i++)
        AppNotification.fromJson({
          'id': newest - (pageNumber - 1) * pageSize - i,
          'title': 'Title',
          'body': 'Body',
        }),
    ],
  );

  @override
  Future<UnreadNotifications> unreadCount() async =>
      const UnreadNotifications(total: 1, unseen: 1);
}

GoRouter _router() => GoRouter(
  routes: [
    for (final path in [
      '/',
      '/notifications',
      '/groups/:id',
      '/groups/:id/journal',
    ])
      GoRoute(path: path, builder: (_, _) => const SizedBox()),
  ],
);

/// The app's frame around [router], so it has a location to change.
Future<void> _pumpRouter(
  WidgetTester tester,
  ProviderContainer container,
  GoRouter router,
) => tester.pumpWidget(
  UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(routerConfig: router),
  ),
);

/// The screen on top, pushed ones included.
String _path(GoRouter router) =>
    router.routerDelegate.currentConfiguration.last.matchedLocation;

void main() {
  late _FakeMessaging messaging;
  late _FakeDevices devices;
  late _FakeNotifications notifications;
  late GoRouter router;
  late ProviderContainer container;

  Future<void> start() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    router = _router();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        pushMessagingProvider.overrideWithValue(messaging),
        devicesRepositoryProvider.overrideWithValue(devices),
        notificationsRepositoryProvider.overrideWithValue(notifications),
        routerProvider.overrideWithValue(router),
        appVersionProvider.overrideWith((_) async => '1.4.0'),
        authControllerProvider.overrideWith(_SignedIn.new),
        authTokenManagerProvider.overrideWithValue(
          AuthTokenManager(
            storage: FakeTokenStorage(tokenPair('1')),
            refresh: (_) async => tokenPair('2'),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(router.dispose);
    container.read(pushControllerProvider);
    await container.read(authControllerProvider.future);
    await pumpEventQueue();
  }

  setUp(() {
    messaging = _FakeMessaging();
    devices = _FakeDevices();
    notifications = _FakeNotifications();
  });

  test(
    'a signed-in start names the channels and registers the phone',
    () async {
      await start();
      expect(messaging.channelNames.single, [
        'Задачи',
        'Учёба',
        'Платежи',
        'Контроль кассы',
        'Зарплата',
        'CRM',
        'Система',
      ]);
      expect(devices.calls.last, {
        'fcm': 'fcm-1',
        'refresh': 'refresh-1',
        'language': 'ru',
        'version': '1.4.0',
      });
    },
  );

  test('another language renames the channels and registers again', () async {
    await start();
    final before = devices.calls.length;
    await container.read(localeProvider.notifier).setLocale(AppLocales.tg);
    await pumpEventQueue();
    expect(messaging.channelNames.last.first, 'Вазифаҳо');
    expect(devices.calls.length, before + 1);
    expect(devices.calls.last['language'], 'tg');
  });

  test('a new FCM address registers again', () async {
    await start();
    expect(devices.calls, hasLength(1));
    messaging
      ..fcm = 'fcm-2'
      ..refreshed.add(null);
    await pumpEventQueue();
    expect(devices.calls, hasLength(2));
    expect(devices.calls.last['fcm'], 'fcm-2');
  });

  testWidgets('a tapped push opens the journal of its lesson and reads it', (
    tester,
  ) async {
    await tester.runAsync(start);
    await _pumpRouter(tester, container, router);
    messaging.opened.add(1542);
    await tester.runAsync(pumpEventQueue);
    await tester.pump();
    await tester.runAsync(pumpEventQueue);
    expect(notifications.read, [1542]);
    expect(_path(router), '/groups/12/journal');
  });

  testWidgets('a push the server does not know opens the list', (tester) async {
    await tester.runAsync(start);
    await _pumpRouter(tester, container, router);
    messaging.opened.add(7);
    await tester.runAsync(pumpEventQueue);
    await tester.pump();
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();
    expect(notifications.read, isEmpty);
    expect(_path(router), '/notifications');
  });

  testWidgets('the push that started the app opens once signed in', (
    tester,
  ) async {
    messaging.launch = 1542;
    await tester.runAsync(start);
    await _pumpRouter(tester, container, router);
    await tester.runAsync(pumpEventQueue);
    await tester.pump();
    await tester.runAsync(pumpEventQueue);
    expect(notifications.read, [1542]);
    expect(_path(router), '/groups/12/journal');
  });

  test('a failing plugin costs its own step, not the registration', () async {
    messaging.broken = true;
    await start();
    expect(messaging.channelNames, isEmpty);
    expect(devices.calls, hasLength(1));
    final push = container.read(pushControllerProvider);
    expect(await push.shouldAskPermission(), isFalse);
  });

  test('a push while the app is open pops up in its channel', () async {
    await start();
    messaging.foreground.add(
      const PushMessage(
        notificationId: 1542,
        title: 'Урок отменён',
        body: 'Текст',
        channelId: 'academic',
      ),
    );
    await pumpEventQueue();
    final (message, channel) = messaging.shown.single;
    expect(message.notificationId, 1542);
    expect(channel.id, 'academic');
    expect(channel.name, 'Учёба');
    expect(channel.important, isTrue);
  });

  test('a push over an open list adds its row, the older pages stay', () async {
    await start();
    final list = notificationsProvider(false);
    container.listen(list, (_, _) {});
    await container.read(list.future);
    await container.read(list.notifier).loadMore();
    expect(container.read(list).requireValue.items, hasLength(24));

    notifications.newest = 25;
    messaging.foreground.add(
      const PushMessage(notificationId: 25, channelId: 'academic'),
    );
    await pumpEventQueue();

    final items = container.read(list).requireValue.items;
    expect(items, hasLength(25));
    expect(items.first.id, 25);
    expect(items.last.id, 1);
  });

  test('the explanation is asked once, then not again', () async {
    await start();
    final push = container.read(pushControllerProvider);
    expect(await push.shouldAskPermission(), isTrue);
    await push.answerPermission(allow: true);
    expect(messaging.permissionRequests, 1);
    expect(await push.shouldAskPermission(), isFalse);
  });

  test('"Не сейчас" asks the system nothing', () async {
    await start();
    final push = container.read(pushControllerProvider);
    await push.answerPermission(allow: false);
    expect(messaging.permissionRequests, 0);
    expect(await push.shouldAskPermission(), isFalse);
  });
}
