import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/students/presentation/screens/staff_student_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/routed_app.dart';

final _l10n = AppLocalizationsRu();

const _student = {
  'id': 52,
  'fullName': 'Фаридун Эшонов',
  'phone': '+992900000123',
  'activeStatus': 0,
  'username': 'faridun',
  'document': '/uploads/documents/52.pdf',
  'guardians': [
    {'phoneNumber': '+992900000999', 'relation': 'Mother'},
  ],
};

const _overdue = {
  'totalDue': 300,
  'previousDebt': 120,
  'dueDate': '2026-12-07',
  'totals': {'isOverdue': true},
  'items': [
    {
      'groupId': 41,
      'groupName': 'English A1',
      'originalAmount': 400,
      'discountAmount': 100,
      'amount': 300,
      'balance': 180,
      'dueDate': '2026-12-07',
      'periodStart': '2026-12-07',
      'periodEnd': '2027-01-07',
    },
  ],
};

Map<String, Object?> _subject(int id, String name) => {
  'groupId': id,
  'groupName': 'Кластер 5 — $name',
  'courseName': 'Кластер 5',
  'isCluster': true,
  'clusterGroupId': 15,
  'clusterGroupName': 'К5 1',
  'isActiveMembership': true,
  'paymentStatus': 1,
  'paymentState': 'Paid',
};

void main() {
  Future<({FakeHttpAdapter adapter, List<OpenedRoute> opened})> pump(
    WidgetTester tester,
    Role role, {
    Map<String, Object?> data = const {},
  }) async {
    final answers = <String, Object?>{
      '/Student/52': _student,
      '/StudentAccounts/student/52': {'accountCode': '674894', 'balance': 150},
      '/Student/52/payment-summary': _overdue,
      '/Student/52/summary': {
        'presentCount': 58,
        'totalLessons': 69,
        'attendanceRatePercent': 84.1,
        'averageGrade': 78.4,
        'scoredLessonsCount': 51,
        'activeGroupsCount': 1,
        'studyingSince': '2026-05-03',
      },
      '/StudentAccounts/student/52/logs': [
        {'id': 1, 'amount': 300, 'typeKey': 'TopUp'},
      ],
      ...data,
    };
    final adapter = FakeHttpAdapter(
      (options) async => jsonBody({
        'statusCode': 200,
        'pageNumber': 1,
        'pageSize': 10,
        'totalPages': 1,
        'totalRecords': 1,
        'data': answers[options.path] ?? const <Object>[],
      }),
    );
    await tester.binding.setSurfaceSize(const Size(400, 2200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final opened = await pumpRoutedApp(
      tester,
      const StaffStudentScreen(studentId: 52),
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
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('the top answers a call: phones, the wallet and the debt', (
    tester,
  ) async {
    await pump(tester, Role.admin);

    expect(find.text('Фаридун Эшонов'), findsOneWidget);
    expect(
      find.text(_l10n.studentStudyingSinceDate('03.05.2026')),
      findsOneWidget,
    );
    expect(find.text('Телефон ученика'), findsOneWidget);
    expect(find.text(formatPhone('+992900000123')), findsOneWidget);
    expect(find.text('Мать'), findsOneWidget);
    expect(find.text(formatTjs(150)), findsOneWidget);
    expect(
      find.text(_l10n.studentWalletAccountNumber('674894')),
      findsOneWidget,
    );
    expect(find.text(formatTjs(300)), findsOneWidget);
    expect(find.text('просрочено с 7\u00A0дек'), findsOneWidget);
    expect(
      find.text(_l10n.studentPreviousDebtIncluded(formatTjs(120))),
      findsOneWidget,
    );
    expect(find.text('Принять оплату'), findsOneWidget);
  });

  testWidgets('says that the wallet pays the coming charge by itself', (
    tester,
  ) async {
    final due = dushanbeNow().add(const Duration(days: 5));
    await pump(
      tester,
      Role.admin,
      data: {
        '/StudentAccounts/student/52': {'accountCode': '1', 'balance': 500},
        '/Student/52/payment-summary': {
          'totalDue': 400,
          'dueDate': formatApiDate(due),
          'items': <Object>[],
        },
      },
    );
    expect(
      find.text(_l10n.studentAutoCharge(formatDayMonthShort(_l10n, due))),
      findsOneWidget,
    );
  });

  testWidgets('"Study": numbers, one card for a cluster, lessons, comments', (
    tester,
  ) async {
    final screen = await pump(
      tester,
      Role.manager,
      data: {
        '/Student/52/groups-overview': [
          _subject(101, 'Математика'),
          _subject(102, 'Физика'),
        ],
        '/Student/52/upcoming-lessons': [
          {
            'date': formatApiDate(dushanbeNow()),
            'startTime': '23:50:00',
            'endTime': '23:59:00',
            'groupId': 101,
            'groupName': 'Кластер 5 — Математика',
            'isCluster': true,
            'clusterGroupId': 15,
            'clusterGroupName': 'К5 1',
            'subjectName': 'Алгебра',
          },
        ],
        '/Journal/student/52/comments': [
          {'id': 1, 'comment': 'Хорошо отвечает', 'groupName': 'Физика 2'},
        ],
      },
    );
    expect(find.text('84%'), findsOneWidget);
    expect(find.text('78'), findsOneWidget);
    expect(find.text('К5 1'), findsOneWidget);
    expect(find.text('Математика'), findsOneWidget);
    expect(find.text('Физика'), findsOneWidget);
    // One payment of the cluster's group, not one per subject.
    expect(find.text(_l10n.studentPaid), findsOneWidget);
    expect(find.text('Хорошо отвечает'), findsOneWidget);
    expect(
      screen.adapter.requests
          .singleWhere((r) => r.path == '/Student/52/upcoming-lessons')
          .queryParameters,
      {'limit': 5},
    );

    await tester.tap(find.text('К5 1'));
    await tester.pumpAndSettle();
    expect(screen.opened.single.location, AppRoutes.clusterGroup(15));
  });

  testWidgets('a lesson of a cluster opens its group as a whole', (
    tester,
  ) async {
    final screen = await pump(
      tester,
      Role.admin,
      data: {
        '/Student/52/upcoming-lessons': [
          {
            'date': formatApiDate(dushanbeNow()),
            'startTime': '23:50:00',
            'groupId': 101,
            'groupName': 'Кластер 5 — Математика',
            'isCluster': true,
            'clusterGroupId': 15,
            'subjectName': 'Алгебра',
          },
        ],
      },
    );
    await tester.tap(find.text('Алгебра'));
    await tester.pumpAndSettle();
    expect(screen.opened.single.location, AppRoutes.clusterGroup(15));
  });

  testWidgets('a student without groups', (tester) async {
    await pump(tester, Role.admin);
    expect(
      find.text('Ученик пока не учится ни в одной группе'),
      findsOneWidget,
    );
    expect(find.text(_l10n.studentMentorCommentsTitle), findsNothing);
  });

  testWidgets('"Payment": the days and the discount of a charge, the wallet', (
    tester,
  ) async {
    final screen = await pump(tester, Role.manager);
    await openTab(tester, _l10n.studentTabPayment);
    expect(find.text('English A1'), findsOneWidget);
    expect(
      find.textContaining(_l10n.joinDiscount(formatTjs(100))),
      findsOneWidget,
    );
    expect(find.textContaining('за 7\u00A0дек'), findsOneWidget);
    expect(find.text('Последние операции'), findsOneWidget);
    expect(
      screen.adapter.requests.map((request) => request.path),
      contains('/StudentAccounts/student/52/logs'),
    );
  });

  testWidgets('"Details": the login and the document', (tester) async {
    await pump(tester, Role.admin);
    await openTab(tester, _l10n.studentTabDetails);
    expect(find.text('faridun'), findsOneWidget);
    expect(find.text('PDF'), findsOneWidget);
    expect(find.text(_l10n.actionOpen), findsOneWidget);
    // The phones stand on their own card above, once.
    expect(find.text(formatPhone('+992900000123')), findsOneWidget);
  });

  testWidgets('a mentor sees neither the money nor the document', (
    tester,
  ) async {
    final screen = await pump(tester, Role.mentor);

    expect(find.text('Фаридун Эшонов'), findsOneWidget);
    expect(find.text('Принять оплату'), findsNothing);
    expect(find.text(_l10n.staffStudentMoney), findsNothing);
    expect(tabs(tester), [_l10n.profileSectionStudy, _l10n.studentTabDetails]);
    await openTab(tester, _l10n.studentTabDetails);
    expect(find.text(_l10n.mentorDocument), findsNothing);
    // The server answers a mentor with 403 here.
    expect(
      screen.adapter.requests.map((request) => request.path),
      isNot(contains('/Student/52/payment-summary')),
    );
  });

  testWidgets('the tabs of an Admin and a Manager', (tester) async {
    await pump(tester, Role.admin);
    expect(tabs(tester), [
      _l10n.profileSectionStudy,
      _l10n.studentTabPayment,
      _l10n.studentTabDetails,
      _l10n.studentTabSms,
    ]);
  });
}
