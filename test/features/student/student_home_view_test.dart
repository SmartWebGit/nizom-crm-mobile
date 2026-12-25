import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/platform/clock_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/unread_notifications.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_recent_lesson.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_upcoming_lesson.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_home_view.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_wallet_tile.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_log_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

import '../../support/test_app.dart';

const _user = AuthUser(
  id: '118',
  principalId: '52',
  fullName: 'Фаридун Эшонов',
  role: Role.student,
);

void main() {
  testWidgets('home: next lesson, wallet with the debt, homework', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpApp(
      tester,
      const StudentHomeView(user: _user, studentId: 52),
      scaffold: false,
      overrides: [
        unreadNotificationsCountProvider.overrideWith(
          (ref) async => UnreadNotifications.none,
        ),
        studentUpcomingLessonsProvider.overrideWith(
          (ref) async => [
            StudentUpcomingLesson.fromJson({
              'date': '2099-01-05',
              'startTime': '11:00:00',
              'endTime': '13:00:00',
              'groupId': 12,
              'groupName': 'Руси 01',
              'classroomName': 'Синфхонаи 2',
              'mentorName': 'Иванов Иван',
            }),
          ],
        ),
        studentRecentLessonsProvider.overrideWith(
          (ref) async => [
            StudentRecentLesson.fromJson({
              'date': '2026-12-07',
              'groupId': 12,
              'groupName': 'Руси 01',
              'topic': 'Падежи',
              'homework': 'Упр. 14–16',
              'attendanceStatus': 0,
              'grade': 8,
            }),
          ],
        ),
        studentWalletBlockProvider(52).overrideWith(
          (ref) async => (
            wallet: const StudentWalletAccount(
              accountCode: '674894',
              balance: 150,
            ),
            payment: StudentPaymentSummary.fromJson({'totalDue': 300}),
          ),
        ),
        studentStudySummaryProvider(52).overrideWith(
          (ref) async => StudentStudySummary.fromJson({
            'activeGroupsCount': 2,
            'presentCount': 9,
            'lateCount': 0,
            'absentCount': 1,
            'attendanceRatePercent': 90,
            'averageGrade': 8.4,
          }),
        ),
        studentCommentsProvider(52).overrideWith((ref) async => const []),
      ],
    );

    expect(find.textContaining('Следующий урок'), findsOneWidget);
    expect(find.text('11:00–13:00'), findsOneWidget);
    expect(find.text('Синфхонаи 2 · Иванов Иван'), findsOneWidget);
    expect(find.text('Открыть группу'), findsOneWidget);
    expect(find.text(formatTjs(150)), findsOneWidget);
    expect(find.text('К оплате: ${formatTjs(300)}'), findsOneWidget);
    expect(find.text('90%'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('Что задали'), findsOneWidget);
    expect(find.text('Упр. 14–16'), findsOneWidget);
    expect(find.text('Оценка 8'), findsOneWidget);
  });

  testWidgets('home without lessons says so', (tester) async {
    await pumpApp(
      tester,
      const StudentHomeView(user: _user, studentId: 52),
      scaffold: false,
      overrides: [
        unreadNotificationsCountProvider.overrideWith(
          (ref) async => UnreadNotifications.none,
        ),
        studentUpcomingLessonsProvider.overrideWith((ref) async => []),
        studentRecentLessonsProvider.overrideWith((ref) async => []),
        studentWalletBlockProvider(52).overrideWith(
          (ref) async =>
              (wallet: null, payment: StudentPaymentSummary.fromJson({})),
        ),
        studentStudySummaryProvider(52)
            .overrideWith((ref) async => StudentStudySummary.fromJson({})),
        studentCommentsProvider(52).overrideWith((ref) async => const []),
      ],
    );

    expect(find.text('Ближайших уроков нет'), findsOneWidget);
    expect(find.text('Всё оплачено'), findsOneWidget);
    expect(find.text('Прошедших уроков пока нет'), findsOneWidget);
    expect(find.text('Комментарии менторов'), findsNothing);
  });

  testWidgets('student home updates live countdown as clock ticks', (
    tester,
  ) async {
    var current = DateTime(2026, 12, 9, 10, 45);
    await pumpApp(
      tester,
      const StudentHomeView(user: _user, studentId: 52),
      scaffold: false,
      overrides: [
        clockNowProvider.overrideWithValue(() => current),
        unreadNotificationsCountProvider.overrideWith(
          (ref) async => UnreadNotifications.none,
        ),
        studentUpcomingLessonsProvider.overrideWith(
          (ref) async => [
            StudentUpcomingLesson.fromJson({
              'date': '2026-12-09',
              'startTime': '11:00:00',
              'endTime': '12:00:00',
              'groupId': 12,
              'groupName': 'Руси 01',
            }),
          ],
        ),
        studentRecentLessonsProvider.overrideWith((ref) async => const []),
        studentWalletBlockProvider(52).overrideWith(
          (ref) async =>
              (wallet: null, payment: StudentPaymentSummary.fromJson({})),
        ),
        studentStudySummaryProvider(52)
            .overrideWith((ref) async => StudentStudySummary.fromJson({})),
        studentCommentsProvider(52).overrideWith((ref) async => const []),
      ],
    );

    expect(find.text('Следующий урок · через 15 мин'), findsOneWidget);

    current = DateTime(2026, 12, 9, 11);
    await tester.pump(const Duration(seconds: 30));
    await tester.pump();

    expect(find.text('Идёт · ещё 60 мин'), findsOneWidget);
  });

  testWidgets(
    'student home shows following lessons, up to 3 comments, and handles narrow 360px at 1.3x',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final now = DateTime(2026, 12, 9, 10, 30);
      await pumpApp(
        tester,
        const MediaQuery(
          data: MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: StudentHomeView(user: _user, studentId: 52),
        ),
        scaffold: false,
        overrides: [
          clockNowProvider.overrideWithValue(() => now),
          unreadNotificationsCountProvider.overrideWith(
            (ref) async => UnreadNotifications.none,
          ),
          studentUpcomingLessonsProvider.overrideWith(
            (ref) async => [
              StudentUpcomingLesson.fromJson({
                'date': '2026-12-09',
                'startTime': '11:00:00',
                'endTime': '12:00:00',
                'groupId': 1,
                'groupName': 'Focus Group',
              }),
              StudentUpcomingLesson.fromJson({
                'date': '2026-12-09',
                'startTime': '14:00:00',
                'endTime': '15:00:00',
                'groupId': 2,
                'groupName': 'Next Lesson 1',
              }),
              StudentUpcomingLesson.fromJson({
                'date': '2026-12-10',
                'startTime': '10:00:00',
                'endTime': '11:00:00',
                'groupId': 3,
                'groupName': 'Next Lesson 2',
              }),
              StudentUpcomingLesson.fromJson({
                'date': '2026-12-11',
                'startTime': '10:00:00',
                'endTime': '11:00:00',
                'groupId': 4,
                'groupName': 'Next Lesson 3',
              }),
              StudentUpcomingLesson.fromJson({
                'date': '2026-12-12',
                'startTime': '10:00:00',
                'endTime': '11:00:00',
                'groupId': 5,
                'groupName': 'Hidden Lesson 4',
              }),
            ],
          ),
          studentRecentLessonsProvider.overrideWith((ref) async => const []),
          studentWalletBlockProvider(52).overrideWith(
            (ref) async =>
                (wallet: null, payment: StudentPaymentSummary.fromJson({})),
          ),
          studentStudySummaryProvider(52).overrideWith(
            (ref) async => StudentStudySummary.fromJson({
              'activeGroupsCount': 3,
              'presentCount': 8,
              'lateCount': 1,
              'absentCount': 1,
              'attendanceRatePercent': 90,
              'averageGrade': 9.2,
            }),
          ),
          studentCommentsProvider(52).overrideWith(
            (ref) async => const [
              StudentJournalComment(
                id: 1,
                groupName: 'English A2',
                comment: 'Comment 1',
                commentCategory: 0,
                commentAuthorName: 'Иванов Иван',
              ),
              StudentJournalComment(
                id: 2,
                groupName: 'English A2',
                comment: 'Comment 2',
                commentCategory: 0,
                commentAuthorName: 'Иванов Иван',
              ),
              StudentJournalComment(
                id: 3,
                groupName: 'English A2',
                comment: 'Comment 3',
                commentCategory: 0,
                commentAuthorName: 'Иванов Иван',
              ),
              StudentJournalComment(
                id: 4,
                groupName: 'English A2',
                comment: 'Hidden Comment 4',
                commentCategory: 0,
                commentAuthorName: 'Иванов Иван',
              ),
            ],
          ),
        ],
      );

      expect(find.text('Ближайшие занятия'), findsOneWidget);
      expect(find.text('Next Lesson 1'), findsOneWidget);
      expect(find.text('Next Lesson 3'), findsOneWidget);
      expect(find.text('Hidden Lesson 4'), findsNothing);
      expect(find.text('Все'), findsWidgets);

      final list = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Комментарии менторов'),
        200,
        scrollable: list,
      );
      expect(find.text('Comment 1'), findsOneWidget);
      expect(find.text('Comment 3'), findsOneWidget);
      expect(find.text('Hidden Comment 4'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('student home shows retry card when comments fail to load', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpApp(
      tester,
      const StudentHomeView(user: _user, studentId: 52),
      scaffold: false,
      overrides: [
        unreadNotificationsCountProvider.overrideWith(
          (ref) async => UnreadNotifications.none,
        ),
        studentUpcomingLessonsProvider.overrideWith((ref) async => const []),
        studentRecentLessonsProvider.overrideWith((ref) async => const []),
        studentWalletBlockProvider(52).overrideWith(
          (ref) async =>
              (wallet: null, payment: StudentPaymentSummary.fromJson({})),
        ),
        studentStudySummaryProvider(52)
            .overrideWith((ref) async => StudentStudySummary.fromJson({})),
        studentCommentsProvider(52).overrideWith(
          (ref) =>
              Future<List<StudentJournalComment>>.error(Exception('offline')),
        ),
      ],
    );

    expect(find.text('Повторить'), findsOneWidget);
  });

  testWidgets('student home hides comments block on 403 forbidden', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpApp(
      tester,
      const StudentHomeView(user: _user, studentId: 52),
      scaffold: false,
      overrides: [
        unreadNotificationsCountProvider.overrideWith(
          (ref) async => UnreadNotifications.none,
        ),
        studentUpcomingLessonsProvider.overrideWith((ref) async => const []),
        studentRecentLessonsProvider.overrideWith((ref) async => const []),
        studentWalletBlockProvider(52).overrideWith(
          (ref) async =>
              (wallet: null, payment: StudentPaymentSummary.fromJson({})),
        ),
        studentStudySummaryProvider(52)
            .overrideWith((ref) async => StudentStudySummary.fromJson({})),
        studentCommentsProvider(52).overrideWith(
          (ref) => Future<List<StudentJournalComment>>.error(
            const ApiException(kind: ApiErrorKind.forbidden, statusCode: 403),
          ),
        ),
      ],
    );

    expect(find.text('Повторить'), findsNothing);
    expect(find.text('Комментарии менторов'), findsNothing);
  });

  testWidgets('student home hides "All" on comments when 3 or fewer exist', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpApp(
      tester,
      const StudentHomeView(user: _user, studentId: 52),
      scaffold: false,
      overrides: [
        unreadNotificationsCountProvider.overrideWith(
          (ref) async => UnreadNotifications.none,
        ),
        studentUpcomingLessonsProvider.overrideWith((ref) async => const []),
        studentRecentLessonsProvider.overrideWith((ref) async => const []),
        studentWalletBlockProvider(52).overrideWith(
          (ref) async =>
              (wallet: null, payment: StudentPaymentSummary.fromJson({})),
        ),
        studentStudySummaryProvider(52)
            .overrideWith((ref) async => StudentStudySummary.fromJson({})),
        studentCommentsProvider(52).overrideWith(
          (ref) async => const [
            StudentJournalComment(
              id: 1,
              groupName: 'English A2',
              comment: 'Only comment',
              commentCategory: 0,
              commentAuthorName: 'Иванов Иван',
            ),
          ],
        ),
      ],
    );

    expect(find.text('Комментарии менторов'), findsOneWidget);
    expect(find.text('Only comment'), findsOneWidget);
    expect(find.text('Все'), findsNothing);
  });

  testWidgets('a cancelled top-up is crossed out with its reason', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const WalletLogRow(
        log: WalletLog(
          id: 1,
          amount: 500,
          operation: WalletOperation.topUp,
          isReversed: true,
          reversalReason: 'Ошибка кассира',
          note: 'cash: 500',
        ),
      ),
    );

    expect(find.text('Пополнение'), findsOneWidget);
    expect(find.textContaining('Отменено: Ошибка кассира'), findsOneWidget);
    expect(find.textContaining('cash'), findsNothing);
    final sum = tester.widget<Text>(find.text('+${formatTjs(500)}'));
    expect(sum.style?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('a cancelling line shows the reason, not its service note', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const WalletLogRow(
        log: WalletLog(
          id: 2,
          amount: -500,
          operation: WalletOperation.reversal,
          isReversed: false,
          reversalReason: 'Ошибка кассира',
          note: 'AntiGravity Reversal for #905',
        ),
      ),
    );

    expect(find.text('Отмена операции'), findsOneWidget);
    expect(find.textContaining('Ошибка кассира'), findsOneWidget);
    expect(find.textContaining('AntiGravity'), findsNothing);
  });

  group('wallet tile', () {
    Future<AppTile> pumpTile(
      WidgetTester tester, {
      required num balance,
      required Map<String, Object?> payment,
    }) async {
      await pumpApp(
        tester,
        StudentWalletTile(
          wallet: StudentWalletAccount(accountCode: '674894', balance: balance),
          payment: StudentPaymentSummary.fromJson(payment),
          onTap: () {},
        ),
      );
      return tester.widget<AppTile>(find.byType(AppTile));
    }

    testWidgets('a sum the balance covers is charged by itself, no alarm', (
      tester,
    ) async {
      final tile = await pumpTile(
        tester,
        balance: 1015.38,
        payment: {'totalDue': 800},
      );

      expect(
        find.text('Спишется с баланса: ${formatTjs(800)}'),
        findsOneWidget,
      );
      expect(tile.state, TileState.normal);
    });

    testWidgets('an overdue sum asks to pay even with money on the balance', (
      tester,
    ) async {
      final tile = await pumpTile(
        tester,
        balance: 1015.38,
        payment: {
          'totalDue': 800,
          'totals': {'isOverdue': true},
        },
      );

      expect(find.text('К оплате: ${formatTjs(800)}'), findsOneWidget);
      expect(tile.state, TileState.attention);
    });
  });
}
