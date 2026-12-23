import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/app.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/router/app_router.dart';
import 'package:nizom_crm_mobile/core/router/splash_done.dart';
import 'package:nizom_crm_mobile/core/settings/language_refetch.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/features/activity/presentation/screens/activity_screen.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/screens/audit_screen.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/screens/language_choice_screen.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/cluster_group_screen.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/cluster_groups_screen.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/screens/course_screen.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/screens/group_detail_screen.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/screens/group_student_screen.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/screens/group_journal_screen.dart';
import 'package:nizom_crm_mobile/features/notifications/data/notifications_repository.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/unread_notifications.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/screens/mentor_salary_screen.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/screens/sms_screen.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_log_sheet.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/screens/unmarked_lessons_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_nav_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/journal/support/fake_journal_repository.dart';

final _l10n = AppLocalizationsRu();

// The mentor's sections, in the order of the bar.
const _today = 0;
const _groups = 1;
const _clusters = 2;
const _salary = 3;
const _profile = 4;

class _SignedIn extends AuthController {
  _SignedIn(this.role);

  final Role role;

  @override
  Future<AuthSession?> build() async => AuthSession(
    token: 'token',
    user: AuthUser(id: '1', fullName: 'Test User', role: role),
  );
}

/// The splash logo has already played: these tests start right in the app.
class _SplashPlayed extends SplashDone {
  @override
  bool build() => true;
}

/// Every request fails at once: the screens show their error states, which is enough here.
Dio _offlineDio() => Dio()
  ..interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) => handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      ),
    ),
  );

/// How many times the numbers of "Today" were loaded.
int _dashboardLoads = 0;

/// One transfer into group 1, still unread.
class _OneTransfer implements NotificationsRepository {
  @override
  Future<AppNotification> byId(int id) async => AppNotification.fromJson({
    'id': 1,
    'type': NotificationTypes.transferredIn,
    'category': 'Academic',
    'title': 'New student',
    'body': 'Moved into your group',
    'isRead': false,
    'data': {
      'entityType': 'Student',
      'entityId': 5,
      'extra': {'sourceGroupId': '2', 'targetGroupId': '1'},
    },
  });

  @override
  Future<PaginatedResponse<AppNotification>> page({
    required int pageNumber,
    required int pageSize,
    bool unreadOnly = false,
  }) async => PaginatedResponse(
    pageNumber: 1,
    pageSize: pageSize,
    totalPages: 1,
    totalRecords: 1,
    data: [await byId(1)],
  );

  @override
  Future<void> archive(int id) async {}

  @override
  Future<UnreadNotifications> unreadCount() async =>
      const UnreadNotifications(total: 1, unseen: 1);

  @override
  Future<void> markSeen() async {}

  @override
  Future<void> markRead(int id) async {}

  @override
  Future<void> readAll() async {}
}

/// One lesson of group 1 in the week.
const _week = MentorDashboard(
  weeklySchedule: [
    MentorScheduleItem(
      dayOfWeek: 1,
      startTime: '10:00',
      endTime: '11:00',
      groupId: 1,
      groupName: 'English B1',
    ),
  ],
);

/// The whole app with its real router, signed in as [role] and standing on the start screen
/// ("Today" of a mentor).
Future<ProviderContainer> _pumpApp(
  WidgetTester tester, {
  Role role = Role.mentor,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(412, 1000);
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final refetch = LanguageRefetch();
  final container = ProviderContainer(
    observers: [refetch],
    overrides: [
      languageRefetchProvider.overrideWithValue(refetch),
      sharedPreferencesProvider.overrideWithValue(prefs),
      authControllerProvider.overrideWith(() => _SignedIn(role)),
      splashDoneProvider.overrideWith(_SplashPlayed.new),
      dioProvider.overrideWithValue(_offlineDio()),
      isOnlineProvider.overrideWith((ref) => Stream.value(true)),
      journalRepositoryProvider.overrideWithValue(
        FakeJournalRepository(lessons: [sampleLesson()]),
      ),
      notificationsRepositoryProvider.overrideWithValue(_OneTransfer()),
      mentorDashboardProvider.overrideWith((ref) async {
        _dashboardLoads++;
        return _week;
      }),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const NizomApp()),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _push(
  WidgetTester tester,
  ProviderContainer container,
  String location,
) async {
  // The push completes when the page is popped; the test only waits for it to show.
  unawaited(container.read(routerProvider).push(location));
  await tester.pumpAndSettle();
}

int _selected(WidgetTester tester) =>
    tester.widget<AppNavBar>(find.byType(AppNavBar)).selectedIndex;

/// Taps the menu item with [icon] in any stroke weight: the active item draws the heavier one.
Future<void> _tapNav(WidgetTester tester, IconData icon) async {
  await tester.tap(
    find.descendant(
      of: find.byType(AppNavBar),
      matching: find.byWidgetPredicate(
        (widget) => widget is Icon && widget.icon?.codePoint == icon.codePoint,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// One unsaved mark: the "present" key of the first student.
Future<void> _markFirstStudent(WidgetTester tester) async {
  await tester.tap(
    find
        .byWidgetPredicate(
          (widget) =>
              widget is StatusKey && widget.status == AttendanceStatus.present,
        )
        .first,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a language switch loads the server data again', (tester) async {
    final container = await _pumpApp(tester);
    final before = _dashboardLoads;

    await container.read(localeProvider.notifier).setLocale(const Locale('en'));
    await tester.pumpAndSettle();

    expect(_dashboardLoads, greaterThan(before));
    expect(_selected(tester), _today);
  });

  testWidgets('a group opened from Today keeps the bar on Today', (
    tester,
  ) async {
    final container = await _pumpApp(tester);

    await _push(tester, container, '${AppRoutes.groups}/1');

    expect(find.byType(GroupDetailScreen), findsOneWidget);
    expect(find.byType(AppNavBar), findsOneWidget);
    expect(_selected(tester), _today);
  });

  testWidgets('a group opened from a cluster keeps the bar on Clusters', (
    tester,
  ) async {
    final container = await _pumpApp(tester);
    await _tapNav(tester, LucideIcons.layers);
    expect(find.byType(ClusterGroupsScreen).hitTestable(), findsOneWidget);
    await _push(tester, container, AppRoutes.clusterGroup(4));
    await _push(tester, container, '${AppRoutes.groups}/1');

    expect(find.byType(GroupDetailScreen), findsOneWidget);
    expect(_selected(tester), _clusters);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ClusterGroupScreen), findsOneWidget);
    expect(_selected(tester), _clusters);
  });

  testWidgets('a signed-in person never sees the language choice', (
    tester,
  ) async {
    // No language was ever saved on this phone (empty prefs), yet the app opens on "Today".
    final container = await _pumpApp(tester);
    expect(find.byType(LanguageChoiceScreen), findsNothing);

    container.read(routerProvider).go(AppRoutes.language);
    await tester.pumpAndSettle();

    expect(find.byType(LanguageChoiceScreen), findsNothing);
    expect(_selected(tester), isNotNull);
  });

  testWidgets('a tap on the active section goes back to its start', (
    tester,
  ) async {
    final container = await _pumpApp(tester);
    await _tapNav(tester, LucideIcons.users);
    await _push(tester, container, '${AppRoutes.groups}/1');
    expect(_selected(tester), _groups);

    await _tapNav(tester, LucideIcons.users);

    expect(find.byType(GroupDetailScreen), findsNothing);
    expect(_selected(tester), _groups);
  });

  for (final reduced in [false, true]) {
    testWidgets('a link to another section moves the bar and the screens '
        '(animations off: $reduced)', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: reduced);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final container = await _pumpApp(tester);

      container.read(routerProvider).go(AppRoutes.mySalary);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(_selected(tester), _salary);
      expect(find.byType(MentorSalaryScreen).hitTestable(), findsOneWidget);
    });
  }

  testWidgets('a section is shown again as it was left', (tester) async {
    final container = await _pumpApp(tester);
    await _tapNav(tester, LucideIcons.users);
    await _push(tester, container, '${AppRoutes.groups}/1');

    await _tapNav(tester, LucideIcons.wallet);
    expect(find.byType(GroupDetailScreen), findsNothing);
    await _tapNav(tester, LucideIcons.users);

    expect(find.byType(GroupDetailScreen), findsOneWidget);
    expect(_selected(tester), _groups);
  });

  testWidgets('Today loads its numbers again when opened again', (
    tester,
  ) async {
    _dashboardLoads = 0;
    await _pumpApp(tester);
    await _tapNav(tester, LucideIcons.users);
    final before = _dashboardLoads;
    expect(before, greaterThan(0));

    await _tapNav(tester, LucideIcons.calendarDays);

    expect(_dashboardLoads, greaterThan(before));
  });

  testWidgets('a journal left in a hidden section does not ask again', (
    tester,
  ) async {
    final container = await _pumpApp(tester);
    await _push(tester, container, AppRoutes.groupJournal(1));
    await _tapNav(tester, LucideIcons.users);
    await _push(tester, container, AppRoutes.groupJournal(1));
    await _markFirstStudent(tester);

    await _tapNav(tester, LucideIcons.wallet);
    await tester.tap(find.text(_l10n.journalDiscardConfirm));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.journalDiscardTitle), findsNothing);
    expect(_selected(tester), _salary);
  });

  testWidgets('the journal has the bar; back returns to where it came from', (
    tester,
  ) async {
    final container = await _pumpApp(tester);

    await _push(tester, container, AppRoutes.groupJournal(1));
    expect(find.byType(GroupJournalScreen), findsOneWidget);
    expect(find.byType(AppNavBar), findsOneWidget);
    expect(_selected(tester), _today);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(GroupJournalScreen), findsNothing);
    expect(_selected(tester), _today);
  });

  testWidgets('another section asks before dropping unsaved marks', (
    tester,
  ) async {
    final container = await _pumpApp(tester);
    await _push(tester, container, AppRoutes.groupJournal(1));
    await _markFirstStudent(tester);

    await _tapNav(tester, LucideIcons.wallet);
    expect(find.text(_l10n.journalDiscardTitle), findsOneWidget);

    await tester.tap(find.text(_l10n.cancel));
    await tester.pumpAndSettle();
    expect(find.byType(GroupJournalScreen), findsOneWidget);

    // The active section is a way out too, so it asks as well.
    await _tapNav(tester, LucideIcons.calendarDays);
    expect(find.text(_l10n.journalDiscardTitle), findsOneWidget);

    await tester.tap(find.text(_l10n.journalDiscardConfirm));
    await tester.pumpAndSettle();
    expect(find.byType(GroupJournalScreen), findsNothing);
  });

  testWidgets('"do not save" drops the marks, also in a section kept alive', (
    tester,
  ) async {
    final container = await _pumpApp(tester);
    await _push(tester, container, AppRoutes.groupJournal(1));
    await _markFirstStudent(tester);
    expect(find.text(_l10n.journalEntrySave), findsOneWidget);

    await _tapNav(tester, LucideIcons.wallet);
    await tester.tap(find.text(_l10n.journalDiscardConfirm));
    await tester.pumpAndSettle();
    await _tapNav(tester, LucideIcons.calendarDays);

    expect(find.byType(GroupJournalScreen), findsOneWidget);
    expect(find.text(_l10n.journalEntrySave), findsNothing);

    // Nothing is unsaved any more: leaving does not ask again.
    await _tapNav(tester, LucideIcons.wallet);
    expect(find.text(_l10n.journalDiscardTitle), findsNothing);
  });

  testWidgets('back with unsaved marks asks too', (tester) async {
    final container = await _pumpApp(tester);
    await _push(tester, container, AppRoutes.groupJournal(1));
    await _markFirstStudent(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(_l10n.journalDiscardTitle), findsOneWidget);
    expect(find.byType(GroupJournalScreen), findsOneWidget);
  });

  testWidgets('a swipe across a section moves to the next one', (tester) async {
    await _pumpApp(tester);

    await tester.flingFrom(const Offset(300, 500), const Offset(-200, 0), 1000);
    await tester.pumpAndSettle();
    expect(_selected(tester), _groups);

    await tester.flingFrom(const Offset(100, 500), const Offset(200, 0), 1000);
    await tester.pumpAndSettle();
    expect(_selected(tester), _today);
  });

  testWidgets('on a group a swipe does not switch sections', (tester) async {
    final container = await _pumpApp(tester);
    await _push(tester, container, '${AppRoutes.groups}/1');

    await tester.flingFrom(const Offset(300, 500), const Offset(-200, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.byType(GroupDetailScreen), findsOneWidget);
    expect(_selected(tester), _today);
  });

  testWidgets('notifications still cover the whole screen', (tester) async {
    final container = await _pumpApp(tester);

    await _push(tester, container, AppRoutes.notifications);

    expect(find.byType(AppNavBar), findsNothing);
  });

  testWidgets('a transfer opens its group; back returns to the section', (
    tester,
  ) async {
    final container = await _pumpApp(tester);
    await _push(tester, container, AppRoutes.notifications);

    await tester.tap(find.text('New student'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(GroupDetailScreen), findsOneWidget);
    expect(find.byType(AppNavBar), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(GroupDetailScreen), findsNothing);
    expect(_selected(tester), _today);
  });

  group('a group opened from a screen that covers the bar', () {
    // The frame with the bar can be on the screen only once, so the group comes without it.
    for (final (cover, screen) in [
      (AppRoutes.unmarkedLessons, UnmarkedLessonsScreen),
      (AppRoutes.activity, ActivityScreen),
      (AppRoutes.audit, AuditScreen),
      (AppRoutes.courseCard(3), CourseScreen),
      (AppRoutes.cohort(4), ClusterGroupScreen),
    ]) {
      testWidgets('$cover: opens over it, back returns to it', (tester) async {
        final container = await _pumpApp(tester, role: Role.manager);
        await _push(tester, container, cover);
        await _push(tester, container, '${AppRoutes.groups}/1');

        expect(tester.takeException(), isNull);
        expect(find.byType(GroupDetailScreen), findsOneWidget);
        expect(find.byType(AppNavBar), findsNothing);

        // From the group on to its journal and one of its students.
        await _push(tester, container, AppRoutes.groupJournal(1));
        expect(find.byType(GroupJournalScreen), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await _push(tester, container, AppRoutes.groupStudent(1, 5));
        expect(find.byType(GroupStudentScreen), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(screen), findsOneWidget);
        expect(find.byType(GroupDetailScreen), findsNothing);
      });
    }

    testWidgets('from the SMS about it', (tester) async {
      final container = await _pumpApp(tester, role: Role.manager);
      await _push(tester, container, AppRoutes.sms);
      final context = tester.element(find.byType(SmsScreen));
      unawaited(
        SmsLogSheet.show(
          context,
          const SmsLog(
            id: 7,
            status: SmsLogStatus.sent,
            text: 'A lesson is moved',
            phoneNumber: '+992900000000',
            relatedEntityName: 'English B1',
            relatedEntityType: SmsRelatedEntityType.group,
            relatedEntityId: 1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('English B1'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(GroupDetailScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(SmsScreen), findsOneWidget);
    });

    testWidgets('a push notification leaves the covering screen for the '
        'group with the bar', (tester) async {
      final container = await _pumpApp(tester, role: Role.manager);
      await _push(tester, container, AppRoutes.unmarkedLessons);

      container.read(routerProvider).go('${AppRoutes.groups}/1');
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(GroupDetailScreen), findsOneWidget);
      expect(find.byType(AppNavBar), findsOneWidget);
    });

    testWidgets('the role rules are those of the group itself', (tester) async {
      final container = await _pumpApp(tester, role: Role.user);
      container.read(routerProvider).go('${AppRoutes.overBar}/groups/1');
      await tester.pumpAndSettle();
      expect(find.byType(GroupDetailScreen), findsNothing);
      expect(find.byType(AppNavBar), findsOneWidget);
    });
  });

  testWidgets('a lesson of the week opens its group; back returns', (
    tester,
  ) async {
    final container = await _pumpApp(tester);
    await _tapNav(tester, LucideIcons.user);
    await _push(tester, container, AppRoutes.profileSchedule);

    await tester.tap(find.textContaining('English B1'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(GroupDetailScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(GroupDetailScreen), findsNothing);
    expect(_selected(tester), _profile);
  });
}
