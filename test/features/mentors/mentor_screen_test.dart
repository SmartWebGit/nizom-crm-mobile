import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/screens/mentor_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/routed_app.dart';

final _l10n = AppLocalizationsRu();

// A Thursday, 10:00 in Dushanbe.
final _now = DateTime(2026, 12, 24, 10);

const _overview = {
  'stats': {'totalStudents': 48, 'activeGroups': 4, 'completedLessons': 132},
  'groups': [
    {
      'groupId': 41,
      'groupName': 'English A1',
      'courseName': 'Английский',
      'lessonDays': '1,3,5',
      'startTime': '14:00:00',
      'endTime': '15:30:00',
      'studentCount': 12,
      'classroomName': '101',
    },
  ],
  'recentLessons': [
    {
      'lessonId': 1,
      'groupId': 42,
      'groupName': 'English A2',
      'presentCount': 0,
      'absentCount': 0,
      'lessonDate': '2026-12-23',
    },
  ],
  'salaryHistory': [
    {
      'payrollRecordId': 501,
      'month': 11,
      'year': 2026,
      'amount': 4200,
      'status': 3,
    },
  ],
  'totalPaid': 24500,
  'weeklySchedule': [
    {
      'dayOfWeek': 4,
      'startTime': '09:00:00',
      'endTime': '10:30:00',
      'groupId': 43,
      'groupName': 'English B1',
      'classroomName': '204',
    },
  ],
  'recentActivities': [
    {
      'id': 1,
      'title': 'Ученик добавлен',
      'subjectType': 'Student',
      'subjectId': 52,
    },
  ],
};

void main() {
  Future<({FakeHttpAdapter adapter, List<OpenedRoute> opened})> pump(
    WidgetTester tester,
    Role role, {
    Object? Function(int asked)? overview,
  }) async {
    var asked = 0;
    final adapter = FakeHttpAdapter((options) async {
      switch (options.path) {
        case '/Mentor/7':
          return jsonBody({
            'statusCode': 200,
            'data': {
              'id': 7,
              'fullName': 'Рустам Назаров',
              'phone': '+992900101050',
              'username': 'rustam',
              'activeStatus': 0,
            },
          });
        case '/Mentor/dashboard':
          final data = overview == null ? _overview : overview(++asked);
          return data == null
              ? jsonBody({'statusCode': 500}, statusCode: 500)
              : jsonBody({'statusCode': 200, 'data': data});
        default:
          return jsonBody({'statusCode': 200, 'data': <Object>[]});
      }
    });
    await tester.binding.setSurfaceSize(const Size(420, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final opened = await pumpRoutedApp(
      tester,
      MentorScreen(mentorId: 7, now: _now),
      scaffold: false,
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        currentRoleProvider.overrideWithValue(role),
        isReadOnlyProvider.overrideWithValue(false),
      ],
    );
    return (adapter: adapter, opened: opened);
  }

  List<String> tabs(WidgetTester tester) => [
    for (final tab in (tester.widget(
      find.byWidgetPredicate((widget) => widget is FolderTabs),
    ) as FolderTabs).tabs)
      tab.label,
  ];

  Future<void> openTab(WidgetTester tester, String label) async {
    final tab = find.text(label).first;
    await tester.ensureVisible(tab);
    await tester.tap(tab);
    await tester.pumpAndSettle();
  }

  testWidgets('the overview is asked for this mentor and fills "Work"', (
    tester,
  ) async {
    final screen = await pump(tester, Role.admin);
    final request = screen.adapter.requests.singleWhere(
      (options) => options.path == '/Mentor/dashboard',
    );
    expect(request.queryParameters, {'mentorId': 7});
    expect(find.text('48'), findsOneWidget);
    expect(find.text('English A1'), findsOneWidget);
    expect(find.text(_l10n.mentorNoTopic), findsOneWidget);
    expect(find.text(_l10n.mentorAttendanceNotMarked), findsOneWidget);

    await tester.tap(find.text('English A1'));
    await tester.pumpAndSettle();
    expect(screen.opened.single.location, '${AppRoutes.groups}/41');
  });

  testWidgets('a group without hours shows its days alone', (tester) async {
    await pump(
      tester,
      Role.admin,
      overview: (_) => {
        ..._overview,
        'groups': [
          {
            'groupId': 41,
            'groupName': 'English A1',
            'courseName': 'English',
            'lessonDays': '1,3',
            'studentCount': 12,
          },
        ],
      },
    );
    expect(find.text('English\nПн · Ср'), findsOneWidget);
  });

  testWidgets('a tab opened once is not asked for again', (tester) async {
    final screen = await pump(tester, Role.manager);
    int asked(String path) =>
        screen.adapter.requests.where((r) => r.path == path).length;
    expect(asked('/Mentor/dashboard'), 1);
    await openTab(tester, _l10n.studentTabDetails);
    await openTab(tester, _l10n.mentorSalaryTitle);
    final all = screen.adapter.requests.length;
    await openTab(tester, _l10n.profileSectionWork);
    await openTab(tester, _l10n.mentorSalaryTitle);
    expect(screen.adapter.requests, hasLength(all));
  });

  testWidgets('an Admin gets no pay, a Manager opens a month of it', (
    tester,
  ) async {
    await pump(tester, Role.admin);
    expect(tabs(tester), [
      _l10n.profileSectionWork,
      _l10n.mentorTabWeek,
      _l10n.studentTabDetails,
      _l10n.mentorActivitiesTitle,
    ]);
    await tester.pumpWidget(const SizedBox());

    final screen = await pump(tester, Role.manager);
    expect(tabs(tester), contains(_l10n.mentorSalaryTitle));
    await openTab(tester, _l10n.mentorSalaryTitle);
    expect(find.text(formatTjs(24500)), findsOneWidget);
    await tester.tap(find.text(formatTjs(4200)));
    await tester.pumpAndSettle();
    expect(screen.opened.single.location, AppRoutes.salaryRecord(501));
  });

  testWidgets('the week starts with today and opens the group', (tester) async {
    final screen = await pump(tester, Role.manager);
    await openTab(tester, _l10n.mentorTabWeek);
    expect(find.text('English B1'), findsOneWidget);
    await tester.tap(find.text('English B1'));
    await tester.pumpAndSettle();
    expect(screen.opened.single.location, '${AppRoutes.groups}/43');
  });

  testWidgets('details and events: the login, the document, the student', (
    tester,
  ) async {
    final screen = await pump(tester, Role.manager);
    await openTab(tester, _l10n.studentTabDetails);
    expect(find.text('rustam'), findsOneWidget);
    expect(find.text(_l10n.mentorDocumentNone), findsOneWidget);

    await openTab(tester, _l10n.mentorActivitiesTitle);
    await tester.tap(find.text('Ученик добавлен'));
    await tester.pumpAndSettle();
    expect(screen.opened.single.location, AppRoutes.studentCard(52));
  });

  testWidgets('a failed overview leaves the card and is asked again', (
    tester,
  ) async {
    await pump(
      tester,
      Role.admin,
      overview: (asked) => asked == 1 ? null : _overview,
    );
    expect(find.text('Рустам Назаров'), findsOneWidget);
    expect(find.text('English A1'), findsNothing);
    await tester.tap(find.text(_l10n.retry));
    await tester.pumpAndSettle();
    expect(find.text('English A1'), findsOneWidget);
  });

  testWidgets('a new mentor: every tab says that it is empty', (tester) async {
    await pump(tester, Role.manager, overview: (_) => <String, Object?>{});
    expect(find.text(_l10n.mentorNoGroups), findsOneWidget);
    expect(find.text(_l10n.mentorRecentLessons), findsNothing);
    await openTab(tester, _l10n.mentorTabWeek);
    expect(find.text(_l10n.mentorNoSchedule), findsOneWidget);
    await openTab(tester, _l10n.mentorSalaryTitle);
    expect(find.text(_l10n.mentorNoSalary), findsOneWidget);
    await openTab(tester, _l10n.mentorActivitiesTitle);
    expect(find.text(_l10n.mentorNoActivities), findsOneWidget);
  });
}
