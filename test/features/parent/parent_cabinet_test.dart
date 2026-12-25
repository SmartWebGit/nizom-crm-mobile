import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/notification_category.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/unread_notifications.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/features/parent/data/parent_repository.dart';
import 'package:nizom_crm_mobile/features/parent/domain/parent_child.dart';
import 'package:nizom_crm_mobile/features/parent/presentation/providers/parent_providers.dart';
import 'package:nizom_crm_mobile/features/parent/presentation/widgets/parent_home_view.dart';
import 'package:nizom_crm_mobile/features/parent/presentation/widgets/parent_profile_view.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

class _FakeNotificationsNotifier extends NotificationsNotifier {
  _FakeNotificationsNotifier(this._items) : super(false);

  final List<AppNotification> _items;
  int? markedReadId;

  @override
  Future<PagedState<AppNotification>> build() async {
    return PagedState<AppNotification>(
      items: _items,
      pageNumber: 1,
      totalPages: 1,
      totalRecords: _items.length,
    );
  }

  @override
  Future<void> markRead(AppNotification notification) async {
    markedReadId = notification.id;
  }
}

void main() {
  const parentUser = AuthUser(id: '99', fullName: '', role: Role.parent);

  group('Role.parent permissions & modules', () {
    test('parses from JWT claim', () {
      expect(Role.fromClaim('Parent'), Role.parent);
    });

    test(
      'may open notifications but not CRM routes, and cannot be managed',
      () {
        expect(canAccessPath(Role.parent, '/'), isTrue);
        expect(canAccessPath(Role.parent, '/profile'), isTrue);
        expect(canAccessPath(Role.parent, '/notifications'), isTrue);
        expect(canAccessPath(Role.parent, '/students'), isFalse);
        expect(canAccessPath(Role.parent, '/groups'), isFalse);
        expect(canAccessPath(Role.parent, '/finance/income'), isFalse);
        expect(canAccessPath(Role.parent, '/tasks'), isFalse);
        expect(canManageRole(Role.superAdmin, Role.parent), isFalse);
        expect(canManageRole(Role.parent, Role.user), isFalse);
      },
    );

    test('shows only Home and Profile in the bottom bar', () {
      final paths = visibleModules(Role.parent).map((m) => m.path).toList();
      expect(paths, [AppRoutes.home, AppRoutes.profile]);
    });
  });

  group('ParentChild & ParentRepository', () {
    test('parses valid child payload and falls back to other relation', () {
      final child = ParentChild.fromJson({
        'id': 812,
        'fullName': 'Алиев Карим',
        'centerId': 3,
        'centerName': 'Nizom Душанбе',
        'relation': 'Mother',
        'imagePath': 'uploads/students/812.jpg',
      });

      expect(child.id, 812);
      expect(child.fullName, 'Алиев Карим');
      expect(child.centerId, 3);
      expect(child.centerName, 'Nizom Душанбе');
      expect(child.relation, ParentRelation.mother);
      expect(child.imagePath, 'uploads/students/812.jpg');

      final fallback = ParentChild.fromJson({
        'id': 1,
        'fullName': 'Test',
        'centerId': 1,
        'centerName': 'Center',
        'relation': 'UnknownRelation',
      });
      expect(fallback.relation, ParentRelation.other);
    });

    test('ParentRepository.children requests GET /parent/children', () async {
      final adapter = FakeHttpAdapter.json({
        'statusCode': 200,
        'data': [
          {
            'id': 812,
            'fullName': 'Алиев Карим',
            'centerId': 3,
            'centerName': 'Nizom Душанбе',
            'relation': 'Father',
          },
        ],
      });
      final repo = ParentRepository(fakeDio(adapter));
      final list = await repo.children();

      expect(adapter.requests.single.path, '/parent/children');
      expect(list, hasLength(1));
      expect(list.single.fullName, 'Алиев Карим');
      expect(list.single.relation, ParentRelation.father);
    });
  });

  testWidgets(
    'ParentHomeView shows empty message when no children are linked',
    (tester) async {
      await pumpApp(
        tester,
        const ParentHomeView(),
        overrides: [
          parentChildrenProvider.overrideWith((ref) async => const []),
          unreadNotificationsCountProvider.overrideWith(
            (ref) async => UnreadNotifications.none,
          ),
          notificationsProvider(false)
              .overrideWith(() => _FakeNotificationsNotifier(const [])),
        ],
      );

      expect(find.text('Мои дети'), findsOneWidget);
      expect(find.textContaining('Нет привязанных детей'), findsOneWidget);
    },
  );

  testWidgets(
    'ParentHomeView switches children, filters notifications, and marks read on tap',
    (tester) async {
      const child1 = ParentChild(
        id: 101,
        fullName: 'Карим Алиев',
        centerId: 1,
        centerName: 'Душанбе',
        relation: ParentRelation.mother,
      );
      const child2 = ParentChild(
        id: 202,
        fullName: 'Мадина Алиева',
        centerId: 2,
        centerName: 'Худжанд',
        relation: ParentRelation.mother,
      );
      const notice1 = AppNotification(
        id: 1,
        type: NotificationTypes.studentWalletTopUp,
        category: NotificationCategory.payments,
        isHigh: false,
        title: 'Оплата Карима',
        body: 'Пополнение 300 TJS',
        link: NotificationLink(
          entityType: 'Student',
          entityId: 101,
          extra: {'studentId': '101'},
        ),
        isRead: false,
        centerName: 'Душанбе',
      );
      const notice2 = AppNotification(
        id: 2,
        type: NotificationTypes.studentLessonCancelled,
        category: NotificationCategory.academic,
        isHigh: true,
        title: 'Урок Мадины отменён',
        body: 'Перенесён на завтра',
        link: NotificationLink(
          entityType: 'Student',
          entityId: 202,
          extra: {'studentId': '202'},
        ),
        isRead: false,
        centerName: 'Худжанд',
      );
      late _FakeNotificationsNotifier notifier;

      await pumpApp(
        tester,
        const ParentHomeView(),
        overrides: [
          parentChildrenProvider.overrideWith(
            (ref) async => const [child1, child2],
          ),
          unreadNotificationsCountProvider.overrideWith(
            (ref) async => const UnreadNotifications(total: 2, unseen: 2),
          ),
          notificationsProvider(false).overrideWith(
            () => notifier = _FakeNotificationsNotifier([notice1, notice2]),
          ),
        ],
      );

      expect(find.text('Все дети'), findsOneWidget);
      expect(find.text('Оплата Карима'), findsOneWidget);
      expect(find.text('Урок Мадины отменён'), findsOneWidget);

      await tester.tap(find.text('Карим Алиев').first);
      await tester.pumpAndSettle();

      expect(find.text('Оплата Карима'), findsOneWidget);
      expect(find.text('Урок Мадины отменён'), findsNothing);

      await tester.tap(find.text('Оплата Карима'));
      await tester.pumpAndSettle();
      expect(notifier.markedReadId, 1);
    },
  );

  testWidgets(
    'ParentHomeView renders error block with retry when loading fails',
    (tester) async {
      await pumpApp(
        tester,
        const ParentHomeView(),
        overrides: [
          parentChildrenProvider.overrideWith(
            (ref) => Future<List<ParentChild>>.error(Exception('offline')),
          ),
          unreadNotificationsCountProvider.overrideWith(
            (ref) async => UnreadNotifications.none,
          ),
          notificationsProvider(false)
              .overrideWith(() => _FakeNotificationsNotifier(const [])),
        ],
      );

      expect(find.text('Повторить'), findsOneWidget);
    },
  );

  testWidgets(
    'ParentProfileView renders safely without duplicating role label or hitting CRM',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await pumpApp(
        tester,
        const ParentProfileView(user: parentUser),
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );

      expect(find.text('Профиль'), findsOneWidget);
      expect(find.text('Родитель'), findsOneWidget);
      expect(find.text('Выйти на всех устройствах'), findsOneWidget);
      expect(find.text('Язык'), findsOneWidget);
      expect(find.text('Тема'), findsOneWidget);
    },
  );
}
