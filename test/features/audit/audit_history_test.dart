import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/audit/data/audit_repository.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_history_sheet.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/widgets/classroom_more_button.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_more_button.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_more_button.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/widgets/course_more_button.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/widgets/employee_more_button.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_more_button.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_more_button.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/staff_student_more_button.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';
import '../clusters/support/cluster_samples.dart';

final _l10n = AppLocalizationsRu();

Map<String, dynamic> _entry(int id, {String field = 'PhoneNumber'}) => {
  'id': id,
  'occurredAt': '2026-10-27T14:38:09.298+05:00',
  'userName': 'Али Каримов',
  'ipAddress': '185.12.34.56',
  'entityType': 'Student',
  'entityId': '58',
  'entityName': 'Суман Хочиева',
  'action': 'Updated',
  'changes': [
    {'field': field, 'old': '900000001', 'new': '900000002'},
  ],
};

Map<String, dynamic> _page(List<Object> data, {int page = 1, int pages = 1}) =>
    {
      'statusCode': 200,
      'data': data,
      'pageNumber': page,
      'pageSize': 20,
      'totalPages': pages,
      'totalRecords': data.length,
    };

/// A "⋯" button of a card, how it is opened and what its history asks for.
typedef _Case = ({
  String name,
  Widget Function() button,
  String tooltip,
  String path,
});

final _cases = <_Case>[
  (
    name: 'student',
    button: () => StaffStudentMoreButton(
      student: StudentProfileDetail.fromJson(const {
        'id': 52,
        'fullName': 'Фаридун Эшонов',
        'gender': 0,
        'activeStatus': 0,
      }),
    ),
    tooltip: _l10n.studentMoreActions,
    path: '/Audit/Student/52',
  ),
  (
    name: 'group',
    button: () => const GroupMoreButton(
      group: Group(
        id: 7,
        name: 'English A1',
        mentor: GroupMentor.none,
        lessonDays: {},
        lessonStartTime: '09:00',
        lessonEndTime: '10:30',
        currentWeek: 0,
        totalWeeks: 0,
        currentStudentsCount: 3,
        isCluster: false,
        started: true,
      ),
    ),
    tooltip: _l10n.groupMoreActions,
    path: '/Audit/Group/7',
  ),
  (
    name: 'mentor',
    button: () => const MentorMoreButton(
      mentor: MentorProfile(id: 7, fullName: 'Назаров'),
    ),
    tooltip: _l10n.mentorMoreActions,
    path: '/Audit/Mentor/7',
  ),
  (
    name: 'employee',
    button: () => EmployeeMoreButton(
      employee: Employee.fromJson(const {
        'id': 9,
        'fullName': 'Назаров Рустам',
        'role': 'Admin',
      }),
    ),
    tooltip: _l10n.employeeMoreActions,
    path: '/Audit/User/9',
  ),
  (
    name: 'course',
    button: () => CourseMoreButton(
      course: Course.fromJson(const {
        'id': 9,
        'courseName': 'Английский',
        'durationInMonth': 6,
        'price': 450.0,
        'status': 0,
      }),
    ),
    tooltip: _l10n.coursesMoreActions,
    path: '/Audit/Course/9',
  ),
  (
    name: 'classroom',
    button: () => ClassroomMoreButton(
      classroom: Classroom.fromJson(const {
        'id': 4,
        'name': 'Кабинет 204',
        'capacity': 14,
        'isActive': true,
      }),
    ),
    tooltip: _l10n.classroomsMoreActions,
    path: '/Audit/Classroom/4',
  ),
  (
    name: 'cluster',
    button: () => ClusterMoreButton(
      cluster: Cluster.fromJson(const {
        'id': 2,
        'name': 'Медицина',
        'durationInMonth': 10,
        'price': 1200,
        'status': 0,
      }),
    ),
    tooltip: _l10n.clustersMoreActions,
    path: '/Audit/Cluster/2',
  ),
  (
    name: 'cluster group',
    button: () =>
        CohortMoreButton(cohort: ClusterGroup.fromJson(clusterJson())),
    tooltip: _l10n.clustersCohortMore,
    path: '/Audit/ClusterGroup/4',
  ),
];

Future<FakeHttpAdapter> _pumpButton(
  WidgetTester tester,
  _Case item, {
  required Role role,
  bool readOnly = false,
}) async {
  final adapter = FakeHttpAdapter(
    (options) async => jsonBody(_page([_entry(1)])),
  );
  await tester.binding.setSurfaceSize(const Size(400, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    item.button(),
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(readOnly),
      currentRoleProvider.overrideWithValue(role),
    ],
  );
  await tester.tap(find.byTooltip(item.tooltip));
  await tester.pumpAndSettle();
  return adapter;
}

void main() {
  test('repository: the whole history of one record, page by page', () async {
    final adapter = FakeHttpAdapter.json(_page([_entry(1)]));

    final page = await AuditRepository(
      fakeDio(adapter),
    ).history(entityType: 'Student', entityId: 58, pageNumber: 2, pageSize: 20);

    final request = adapter.requests.single;
    expect(request.path, '/Audit/Student/58');
    expect(request.queryParameters, {'pageNumber': 2, 'pageSize': 20});
    final record = page.data.single;
    expect(record.userName, 'Али Каримов');
    expect(record.ipAddress, '185.12.34.56');
    expect(record.occurredAt, isNotNull);
  });

  for (final item in _cases) {
    group('the card of a ${item.name}', () {
      testWidgets('a manager opens the history of the record', (tester) async {
        final adapter = await _pumpButton(tester, item, role: Role.manager);

        await tester.tap(find.text(_l10n.auditHistoryAction));
        await tester.pumpAndSettle();

        expect(adapter.requests.map((r) => r.path), contains(item.path));
        expect(find.text(_l10n.auditHistoryTitle), findsOneWidget);
        expect(find.text('Али Каримов · 185.12.34.56'), findsOneWidget);
      });

      testWidgets('an admin has no history in the menu', (tester) async {
        await _pumpButton(tester, item, role: Role.admin);

        expect(find.text(_l10n.auditHistoryAction), findsNothing);
      });
    });
  }

  testWidgets('a paused subscription leaves the manager only the history', (
    tester,
  ) async {
    await _pumpButton(
      tester,
      _cases.firstWhere((item) => item.name == 'mentor'),
      role: Role.manager,
      readOnly: true,
    );

    expect(find.text(_l10n.auditHistoryAction), findsOneWidget);
    expect(find.text(_l10n.mentorEditAction), findsNothing);
    expect(find.text(_l10n.mentorDeleteAction), findsNothing);
    expect(find.text(_l10n.subscriptionReadOnlyBanner), findsNothing);
  });

  testWidgets('the history shows 20 entries and "Show more" brings the rest', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter((options) async {
      final next = options.queryParameters['pageNumber'] == 2;
      return jsonBody(
        _page(
          next ? [_entry(2, field: 'Address')] : [_entry(1)],
          page: next ? 2 : 1,
          pages: 2,
        ),
      );
    });
    await tester.binding.setSurfaceSize(const Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => AuditHistorySheet.show(
            context,
            entityType: 'Student',
            entityId: 58,
            title: 'Суман Хочиева',
          ),
          child: const Text('open'),
        ),
      ),
      overrides: [dioProvider.overrideWithValue(fakeDio(adapter))],
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Суман Хочиева'), findsOneWidget);
    expect(find.text(_l10n.auditHistoryMore), findsOneWidget);
    expect(find.text('Али Каримов · 185.12.34.56'), findsOneWidget);

    await tester.tap(find.text(_l10n.auditHistoryMore));
    await tester.pumpAndSettle();

    expect(find.text('Али Каримов · 185.12.34.56'), findsNWidgets(2));
    expect(find.text(_l10n.auditHistoryMore), findsNothing);
  });

  testWidgets('a record without changes says so', (tester) async {
    final adapter = FakeHttpAdapter.json(_page(const []));
    await pumpApp(
      tester,
      const AuditHistorySheet(
        target: (entityType: 'Group', entityId: 7),
        title: 'English A1',
      ),
      overrides: [dioProvider.overrideWithValue(fakeDio(adapter))],
    );

    expect(find.text(_l10n.auditHistoryEmpty), findsOneWidget);
  });
}
