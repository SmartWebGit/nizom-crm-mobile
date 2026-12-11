import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidates_providers.dart';
import 'package:nizom_crm_mobile/features/desk/domain/cash_day.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_attendance.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_lessons.dart';
import 'package:nizom_crm_mobile/features/desk/domain/debt_row.dart';
import 'package:nizom_crm_mobile/features/desk/domain/upcoming_payment.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/staff_home_view.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/unread_notifications.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

import '../../support/test_app.dart';

AuthUser _user(Role role) =>
    AuthUser(id: '7', principalId: '7', fullName: 'Нигина Саидова', role: role);

PaginatedResponse<T> _page<T>(List<T> rows, int total) => PaginatedResponse(
  pageNumber: 1,
  pageSize: 3,
  totalPages: (total / 3).ceil(),
  totalRecords: total,
  data: rows,
);

List<Override> _overrides({UnmarkedLessons unmarked = UnmarkedLessons.none}) =>
    [
      unreadNotificationsCountProvider.overrideWith(
        (ref) async => UnreadNotifications.none,
      ),
      deskCashProvider.overrideWith(
        (ref) async => const CashToday(
          today: CashDay(income: 5200, expense: 300),
          yesterday: CashDay(income: 1000),
        ),
      ),
      deskAttendanceProvider.overrideWith(
        (ref) async => DayAttendance.fromJson({
          'summary': {
            'totalStudents': 12,
            'totalArrived': 10,
            'totalLate': 1,
            'totalAbsent': 2,
          },
          'items': [
            {
              'groupName': 'English A1',
              'absentStudents': [
                {
                  'studentId': 502,
                  'fullName': 'Алишер Рахмонов',
                  'phoneNumber': '+992900000124',
                  'consecutiveAbsentDays': 3,
                },
              ],
            },
          ],
        }),
      ),
      deskLessonsProvider.overrideWith(
        (ref) async => DayLessons(
          summary: const DayLessonsSummary(
            totalLessons: 18,
            inProgressCount: 2,
            missingCount: 2,
            incompleteCount: 1,
          ),
          lessons: [
            DayLesson.fromJson({
              'lessonId': 1,
              'groupId': 41,
              'groupName': 'Math 9',
              'mentorName': 'Рустам Назаров',
              'startTime': '09:00:00',
              'status': 0,
            }),
          ],
        ),
      ),
      deskUnmarkedProvider.overrideWith((ref) async => unmarked),
      deskDebtsProvider.overrideWith(
        (ref) async => (
          summary: const DebtSummary(uniqueDebtors: 21, totalBalance: 8450),
          page: _page([
            DebtRow.fromJson({
              'studentId': 501,
              'studentName': 'Фотима Каримова',
              'guardianPhone': '+992900000999',
              'groupName': 'English A1',
              'balance': 350,
              'dueDate': '2026-11-01',
              'isOverdue': true,
            }),
          ], 23),
        ),
      ),
      deskNewCandidatesProvider.overrideWith(
        (ref) async => _page([
          Candidate.fromJson(const {
            'id': 77,
            'fullName': 'Фарход Ализода',
            'phoneNumber': '+992900002222',
            'age': 14,
            'courseName': 'Английский',
            'status': 1,
          }),
        ], 5),
      ),
      deskUpcomingProvider.overrideWith(
        (ref) async => (
          totalAmount: 400,
          page: _page([
            UpcomingPayment.fromJson({
              'studentId': 612,
              'fullName': 'Рустам Назаров',
              'groupName': 'Кластер 5',
              'dueDate': '2026-12-14',
              'amount': 400,
              'walletBalance': 0,
            }),
          ], 1),
        ),
      ),
    ];

void main() {
  testWidgets('front desk: till, attendance, debtors, payments due', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpApp(
      tester,
      StaffHomeView(user: _user(Role.admin)),
      scaffold: false,
      overrides: _overrides(),
    );

    expect(find.text('Касса сегодня'), findsOneWidget);
    expect(find.text(formatTjs(5200)), findsOneWidget);
    expect(find.text('вчера ${formatTjs(1000)}'), findsOneWidget);
    // An Admin gets no day's result: without salaries it would mislead.
    expect(find.text('Итог дня'), findsNothing);

    expect(find.text('Пришли 10 из 12'), findsOneWidget);
    expect(find.text('Алишер Рахмонов'), findsOneWidget);
    expect(find.text('English A1 · 3 урока подряд'), findsOneWidget);

    expect(find.text('Должники месяца'), findsOneWidget);
    expect(find.text('Фотима Каримова'), findsOneWidget);
    expect(find.text('Все должники · 21'), findsOneWidget);

    expect(find.text('Скоро платить'), findsOneWidget);
    expect(find.text('Рустам Назаров'), findsOneWidget);

    expect(find.text('Новые заявки'), findsOneWidget);
    expect(find.text('Фарход Ализода'), findsOneWidget);
    expect(find.text('Все заявки · 5'), findsOneWidget);

    // Lessons of the day are the manager's block; no unmarked lessons, no block.
    expect(find.text('Уроки сегодня'), findsNothing);
    expect(find.text('Не отмечены проведёнными'), findsNothing);
  });

  testWidgets(
    'manager: lessons of the day and unmarked lessons, no payments due',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await pumpApp(
        tester,
        StaffHomeView(user: _user(Role.manager)),
        scaffold: false,
        overrides: _overrides(
          unmarked: UnmarkedLessons(
            lessons: [
              UnmarkedLesson.fromJson({
                'lessonId': 3,
                'groupId': 44,
                'groupName': 'Physics 7',
                'lessonDate': '2026-11-20',
              }),
            ],
            total: 4,
          ),
        ),
      );

      expect(find.text('Уроки сегодня'), findsOneWidget);
      expect(find.text('Без темы или Д/З: 3'), findsOneWidget);
      expect(find.text('Math 9'), findsOneWidget);
      expect(find.text('Нет темы и Д/З'), findsOneWidget);

      expect(find.text('Не отмечены проведёнными'), findsOneWidget);
      expect(find.textContaining('Physics 7'), findsOneWidget);
      expect(find.text('Ещё 3 — в журналах групп'), findsOneWidget);

      expect(find.text('Должники месяца'), findsOneWidget);
      expect(find.text('Скоро платить'), findsNothing);
      expect(find.text('Посещаемость сегодня'), findsNothing);
      expect(find.text('Новые заявки'), findsNothing);
    },
  );
}
