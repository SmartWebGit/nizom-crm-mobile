import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/unread_notifications.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_entry.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_group_row.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_recent_lesson.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_schedule.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_upcoming_lesson.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_home_view.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_recent_lesson_row.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_schedule_lesson_row.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

final _l10n = AppLocalizationsRu();

/// [child] at `/` of a router whose group screen only says which group it is.
Future<void> _pumpRouted(
  WidgetTester tester,
  Widget child, {
  List<Override> overrides = const [],
}) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(body: child),
      ),
      GoRoute(
        path: '${AppRoutes.groups}/:id',
        builder: (_, state) =>
            Scaffold(body: Text('group ${state.pathParameters['id']}')),
      ),
      GoRoute(
        path: '${AppRoutes.clusterGroups}/:id',
        builder: (_, state) =>
            Scaffold(body: Text('cluster group ${state.pathParameters['id']}')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: AppLocales.ru,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

StudentUpcomingLesson _upcoming(int groupId) => StudentUpcomingLesson.fromJson({
  'date': '2099-01-05',
  'startTime': '11:00:00',
  'endTime': '13:00:00',
  'groupId': groupId,
  'groupName': 'Руси 01',
});

StudentRecentLesson _recent(int groupId) => StudentRecentLesson.fromJson({
  'date': '2026-12-07',
  'groupId': groupId,
  'groupName': 'Руси 01',
  'homework': 'Упр. 14–16',
});

void main() {
  testWidgets('the next lesson and a homework row open their group', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final overrides = [
      unreadNotificationsCountProvider.overrideWith(
        (ref) async => UnreadNotifications.none,
      ),
      studentUpcomingLessonsProvider.overrideWith(
        (ref) async => [_upcoming(12)],
      ),
      studentRecentLessonsProvider.overrideWith((ref) async => [_recent(14)]),
      studentWalletBlockProvider(52).overrideWith(
        (ref) async => (
          wallet: null,
          payment: StudentPaymentSummary.fromJson({'totalDue': 0}),
        ),
      ),
    ];
    const user = AuthUser(
      id: '118',
      principalId: '52',
      fullName: 'Фаридун Эшонов',
      role: Role.student,
    );

    await _pumpRouted(
      tester,
      const StudentHomeView(user: user, studentId: 52),
      overrides: overrides,
    );
    expect(find.text(_l10n.studentOpenSchedule), findsNothing);
    await tester.tap(find.text(_l10n.studentOpenGroup));
    await tester.pumpAndSettle();
    expect(find.text('group 12'), findsOneWidget);

    await _pumpRouted(
      tester,
      const StudentHomeView(user: user, studentId: 52),
      overrides: overrides,
    );
    await tester.tap(find.text('Упр. 14–16'));
    await tester.pumpAndSettle();
    expect(find.text('group 14'), findsOneWidget);
  });

  testWidgets('a schedule row without its group is not pressed', (
    tester,
  ) async {
    await _pumpRouted(
      tester,
      StudentScheduleLessonRow(
        entry: StudentScheduleLesson(lesson: _upcoming(0), live: false),
      ),
    );
    expect(tester.widget<AppTile>(find.byType(AppTile)).onTap, isNull);
  });

  testWidgets('a schedule row opens its group', (tester) async {
    await _pumpRouted(
      tester,
      StudentScheduleLessonRow(
        entry: StudentScheduleLesson(lesson: _upcoming(12), live: false),
      ),
    );
    await tester.tap(find.byType(AppTile));
    await tester.pumpAndSettle();
    expect(find.text('group 12'), findsOneWidget);
  });

  testWidgets('a lesson on its group screen is not pressed again', (
    tester,
  ) async {
    await _pumpRouted(
      tester,
      StudentRecentLessonRow(
        lesson: _recent(12),
        now: dushanbeNow(),
        inGroup: true,
      ),
    );
    expect(tester.widget<AppTile>(find.byType(AppTile)).onTap, isNull);
  });

  group('groups of a student', () {
    StudentGroupOverviewItem item(Map<String, Object?> json) =>
        StudentGroupOverviewItem.fromJson({
          'groupId': 21,
          'groupName': 'Английский B1',
          'courseName': 'Английский',
          ...json,
        });

    StudentGroupRow row(Map<String, Object?> json, {bool forSelf = false}) =>
        StudentGroupRow(
          entry: StudentGroupEntry([item(json)]),
          forSelf: forSelf,
        );

    const cluster = {
      'groupName': 'Кластер 5 — Математика',
      'courseName': 'Кластер 5',
      'isCluster': true,
      'clusterGroupId': 3,
      'clusterGroupName': 'К5 1',
    };

    testWidgets('the student opens a subject of their cluster group', (
      tester,
    ) async {
      await _pumpRouted(tester, row(cluster, forSelf: true));
      await tester.tap(find.text('Математика'));
      await tester.pumpAndSettle();
      expect(find.text('group 21'), findsOneWidget);
    });

    testWidgets('the staff open the cluster group as a whole', (tester) async {
      await _pumpRouted(tester, row(cluster));
      await tester.tap(find.text('К5 1'));
      await tester.pumpAndSettle();
      expect(find.text('cluster group 3'), findsOneWidget);
    });

    testWidgets('a group the student left stays shut for them', (tester) async {
      const left = {'isActiveMembership': false};
      await _pumpRouted(tester, row(left, forSelf: true));
      expect(tester.widget<AppTile>(find.byType(AppTile)).onTap, isNull);

      await _pumpRouted(tester, row(left));
      await tester.tap(find.byType(AppTile));
      await tester.pumpAndSettle();
      expect(find.text('group 21'), findsOneWidget);
    });

    testWidgets('a coming payment is said with its day and sum', (
      tester,
    ) async {
      await _pumpRouted(
        tester,
        row({
          'paymentStatus': 2,
          'upcomingDueDate': '2026-12-30',
          'upcomingAmount': 400,
        }),
      );
      expect(
        find.text(
          _l10n.studentGroupPaymentDue(
            formatDayMonthShort(_l10n, DateTime(2026, 12, 30)),
            formatTjs(400),
          ),
        ),
        findsOneWidget,
      );
      expect(find.byType(StatusBadge), findsOneWidget);
    });

    testWidgets('a debt without a coming sum is overdue', (tester) async {
      await _pumpRouted(tester, row({'paymentStatus': 2}));
      expect(find.text(_l10n.paymentStateOverdue), findsOneWidget);

      await _pumpRouted(
        tester,
        row({'paymentStatus': 2, 'upcomingDueDate': '2026-12-30'}),
      );
      expect(find.text(_l10n.paymentStateOverdue), findsOneWidget);
    });

    testWidgets('a mentor gets no payment mark', (tester) async {
      await _pumpRouted(tester, row(const {}));
      expect(find.byType(StatusBadge), findsNothing);
    });
  });
}
