import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidates_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/expiring_subgroup.dart';
import 'package:nizom_crm_mobile/features/desk/domain/cash_day.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_attendance.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_lessons.dart';
import 'package:nizom_crm_mobile/features/desk/domain/debt_row.dart';
import 'package:nizom_crm_mobile/features/desk/domain/staff_birthday.dart';
import 'package:nizom_crm_mobile/features/desk/domain/upcoming_payment.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/staff_home_view.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/unread_notifications.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/features/reports/domain/attention_item.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

import '../../support/routed_app.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

AuthUser _user(Role role) =>
    AuthUser(id: '7', principalId: '7', fullName: 'Нигина Саидова', role: role);

PaginatedResponse<T> _page<T>(List<T> rows, int total) => PaginatedResponse(
  pageNumber: 1,
  pageSize: 3,
  totalPages: (total / 3).ceil(),
  totalRecords: total,
  data: rows,
);

List<Override> _overrides({
  UnmarkedLessons unmarked = UnmarkedLessons.none,
  List<AttentionItem> attention = const [],
  CashControlSummary? cash,
  List<ExpiringSubgroup> expiring = const [],
  List<StaffBirthday> birthdays = const [],
  Future<CashControlSummary> Function()? loadCash,
  Future<List<ExpiringSubgroup>> Function()? loadExpiring,
}) => [
  isReadOnlyProvider.overrideWithValue(false),
  attentionProvider.overrideWith((ref) async => attention),
  deskCashAlertsProvider.overrideWith(
    (ref) async =>
        await loadCash?.call() ?? cash ?? CashControlSummary.fromJson(const {}),
  ),
  deskExpiringSubgroupsProvider.overrideWith(
    (ref) async => await loadExpiring?.call() ?? expiring,
  ),
  deskBirthdaysProvider.overrideWith((ref) async => birthdays),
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

    expect(find.text('10/12'), findsOneWidget);
    expect(find.text(_l10n.deskAttendanceArrivedLabel), findsOneWidget);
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

    // Nothing needs a look: these blocks leave no empty titles behind.
    expect(find.text(_l10n.reportsAttentionTitle), findsNothing);
    expect(find.text(_l10n.deskCashAlerts), findsNothing);
    expect(find.text(_l10n.deskExpiringTitle), findsNothing);
    expect(find.text(_l10n.deskBirthdaysTitle), findsNothing);
  });

  testWidgets('what needs a look: the points the home has no block for, three '
      'at most', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 3200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final opened = await pumpRoutedApp(
      tester,
      StaffHomeView(user: _user(Role.admin)),
      overrides: _overrides(
        attention: [
          for (final (key, title) in const [
            (AttentionItem.lessonsNotHeld, 'Уроки не отмечены'),
            (AttentionItem.newCandidates, 'Новые заявки ждут'),
            ('oldDebts', 'Старые долги'),
            ('absences', 'Пропускают подряд'),
            ('smallGroups', 'Маленькие группы'),
            ('noTopic', 'Уроки без темы'),
          ])
            AttentionItem.fromJson({'key': key, 'title': title, 'count': 2}),
        ],
        cash: CashControlSummary.fromJson(const {'smsProblems': 4}),
      ),
    );

    expect(find.text('Уроки не отмечены'), findsNothing);
    expect(find.text('Новые заявки ждут'), findsNothing);
    expect(find.text('Старые долги'), findsOneWidget);
    expect(find.text('Маленькие группы'), findsOneWidget);
    expect(find.text('Уроки без темы'), findsNothing);
    // The cash control watches the front desk itself: the Admin does not see it.
    expect(find.text(_l10n.deskCashAlerts), findsNothing);

    // The screen behind the button lists all six.
    await tester.tap(find.text(_l10n.deskShowAll(6)));
    await tester.pumpAndSettle();
    expect(opened.single.location, AppRoutes.reportsAttention);
  });

  testWidgets('manager: the cash control\'s row opens its tab', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 3200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final opened = await pumpRoutedApp(
      tester,
      StaffHomeView(user: _user(Role.manager)),
      overrides: _overrides(
        cash: CashControlSummary.fromJson(const {'smsProblems': 4}),
      ),
    );

    expect(find.text(_l10n.deskCashAlerts), findsOneWidget);
    await tester.tap(find.text(_l10n.cashSmsProblems));
    await tester.pumpAndSettle();
    expect(opened.single.location, '${AppRoutes.cashControl}?tab=sms');
  });

  testWidgets('subgroups out of dates open their cluster group; one never '
      'launched shows no date', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 3200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final opened = await pumpRoutedApp(
      tester,
      StaffHomeView(user: _user(Role.manager)),
      overrides: _overrides(
        expiring: [
          for (final row in const [
            {
              'groupId': 1,
              'clusterGroupId': 15,
              'clusterGroupName': 'Кластер 5',
              'subjectName': 'Физика',
              'mentorName': 'Рустам Назаров',
              'endDate': '2026-12-10',
              'scheduleExpired': true,
              'started': true,
            },
            {
              'groupId': 2,
              'clusterGroupId': 16,
              'clusterGroupName': 'Кластер 6',
              'subjectName': 'Химия',
              'endDate': '2026-12-12',
              'scheduleExpired': true,
              'started': false,
            },
          ])
            ExpiringSubgroup.fromJson(row),
        ],
      ),
    );

    expect(find.text(_l10n.deskExpiringTitle), findsOneWidget);
    expect(find.text(_l10n.clusterBlockOver), findsOneWidget);
    expect(
      find.text(
        'Рустам Назаров · ${_l10n.deskExpiringUntil(formatDayMonthShort(_l10n, DateTime(2026, 12, 10)))}',
      ),
      findsOneWidget,
    );
    expect(find.text(_l10n.clustersNotLaunched), findsOneWidget);
    expect(find.textContaining('12 '), findsNothing);

    await tester.tap(find.text('Кластер 5 · Физика'));
    await tester.pumpAndSettle();
    expect(opened.single.location, AppRoutes.cohort(15));
  });

  testWidgets(
    'a warning block that did not load says so, with "Retry"; one the '
    'role may not see stays away',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 3200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var asked = 0;
      await pumpRoutedApp(
        tester,
        StaffHomeView(user: _user(Role.manager)),
        overrides: _overrides(
          loadCash: () async {
            asked++;
            if (asked > 1) {
              return CashControlSummary.fromJson(const {'smsProblems': 4});
            }
            throw const ApiException(
              kind: ApiErrorKind.server,
              statusCode: 500,
            );
          },
          loadExpiring: () async => throw const ApiException(
            kind: ApiErrorKind.forbidden,
            statusCode: 403,
          ),
        ),
      );

      expect(find.text(_l10n.deskCashAlerts), findsOneWidget);
      expect(find.text(_l10n.cashSmsProblems), findsNothing);
      expect(find.text(_l10n.deskExpiringTitle), findsNothing);

      await tester.tap(find.text(_l10n.retry));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.cashSmsProblems), findsOneWidget);
      expect(find.text(_l10n.retry), findsNothing);
    },
  );

  testWidgets('birthdays: today\'s is marked, the rest unfold in place', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 3200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final today = dushanbeNow();
    await pumpApp(
      tester,
      StaffHomeView(user: _user(Role.admin)),
      scaffold: false,
      overrides: _overrides(
        birthdays: [
          for (final (index, name) in const [
            'Азиза',
            'Баҳром',
            'Валӣ',
            'Гулноз',
          ].indexed)
            StaffBirthday(
              userId: index + 1,
              fullName: name,
              // A leap year, so every day of the coming week exists in it.
              dateOfBirth: DateTime(2000, today.month, today.day + index),
              role: Role.mentor,
            ),
        ],
      ),
    );

    expect(find.text(_l10n.deskBirthdaysTitle), findsOneWidget);
    expect(find.text(_l10n.dateToday), findsOneWidget);
    expect(find.text('Валӣ'), findsOneWidget);
    expect(find.text('Гулноз'), findsNothing);

    await tester.tap(find.text(_l10n.deskShowAllAbsent(4)));
    await tester.pumpAndSettle();
    expect(find.text('Гулноз'), findsOneWidget);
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
      expect(find.text('3'), findsOneWidget);
      expect(find.text(_l10n.deskLessonsGapsLabel), findsOneWidget);
      expect(find.text('Math 9'), findsOneWidget);
      expect(find.text('Нет темы и Д/З'), findsOneWidget);

      expect(find.text('Не отмечены проведёнными'), findsOneWidget);
      expect(find.textContaining('Physics 7'), findsOneWidget);
      expect(find.text('Все не отмеченные · 4'), findsOneWidget);

      expect(find.text('Должники месяца'), findsOneWidget);
      expect(find.text('Скоро платить'), findsNothing);
      expect(find.text('Посещаемость сегодня'), findsNothing);
      expect(find.text('Новые заявки'), findsNothing);
    },
  );
}
