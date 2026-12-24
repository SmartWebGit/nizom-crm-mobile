import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/navigation/staff_cluster_path.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cluster_groups_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/data/clusters_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cohort_students_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cohorts_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_form.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_form.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_student.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/lesson_dates_pick.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_draft.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_plan.dart';

import '../../support/fake_http_adapter.dart';

const _draft = SubgroupDraft(
  subjectId: 3,
  subjectName: 'Физика',
  mentorId: 7,
  classroomId: 2,
  start: TimeOfDay(hour: 14, minute: 0),
  end: TimeOfDay(hour: 15, minute: 30),
);

final _withDates = SubgroupDraft(
  subjectId: 3,
  subjectName: 'Физика',
  mentorId: 7,
  start: const TimeOfDay(hour: 14, minute: 0),
  end: const TimeOfDay(hour: 15, minute: 30),
  dates: {DateTime(2027, 2, 3), DateTime(2027, 2)},
);

Map<String, String> _fields(Object? data) =>
    Map.fromEntries((data! as FormData).fields);

void main() {
  group('domain', () {
    test('a cluster with its subject menu', () {
      final cluster = Cluster.fromJson({
        'id': 2,
        'name': ' Медицина ',
        'durationInMonth': 10,
        'price': '1200.5',
        'status': 0,
        'centerId': 1,
        'subjects': [
          {'subjectId': 3, 'subjectName': 'Физика', 'hasGroup': true},
          {'subjectId': 4, 'subjectName': 'Химия'},
        ],
      });
      expect(cluster.name, 'Медицина');
      expect(cluster.price, 1200.5);
      expect(cluster.status, GroupStatus.active);
      expect(cluster.subjects.map((s) => s.subjectName), ['Физика', 'Химия']);
      expect(cluster.subjects.first.hasGroup, isTrue);
      expect(cluster.subjects.last.hasGroup, isFalse);
    });

    test('a student who left keeps the reason and the day', () {
      final student = CohortStudent.fromJson({
        'studentId': '15',
        'studentName': 'Алиев Б.',
        'isLeft': true,
        'leftReason': 'переехал',
        'leaveDate': '2026-11-02',
      });
      expect(student.studentId, 15);
      expect(student.isLeft, isTrue);
      expect(student.leftReason, 'переехал');
      expect(student.leaveDate, DateTime(2026, 11, 2));
    });

    test('a subgroup is complete with a mentor, a sane time and a date', () {
      expect(_draft.isComplete, isFalse);
      expect(_withDates.isComplete, isTrue);
      final reversed = SubgroupDraft(
        subjectId: 3,
        subjectName: '',
        mentorId: 7,
        start: const TimeOfDay(hour: 16, minute: 0),
        end: const TimeOfDay(hour: 15, minute: 0),
        dates: {DateTime(2027)},
      );
      expect(reversed.isComplete, isFalse);
    });

    test('a new cluster group sends its subgroups under subgroups[i]', () {
      final fields = Map.fromEntries(
        CohortForm(
          name: ' НЦТ ',
          clusterId: 2,
          startDate: DateTime(2027),
          subgroups: [_withDates],
        ).toFields(),
      );
      expect(fields['name'], 'НЦТ');
      expect(fields['clusterId'], '2');
      expect(fields['startDate'], '2027-01-01');
      expect(fields.containsKey('endDate'), isFalse);
      expect(fields['subgroups[0].subjectId'], '3');
      expect(fields['subgroups[0].mentorId'], '7');
      expect(fields['subgroups[0].lessonStartTime'], startsWith('14:00'));
      expect(fields['subgroups[0].dates[0]'], '2027-02-01');
      expect(fields['subgroups[0].dates[1]'], '2027-02-03');
    });

    test('a subgroup edit keeps the description and asks about conflicts', () {
      final fields = Map.fromEntries(
        const SubgroupEdit(
          name: 'Физика',
          mainMentorId: 7,
          description: 'утро',
        ).toFields(confirmConflicts: true),
      );
      expect(fields, {
        'Name': 'Физика',
        'MentorId': '7',
        'Description': 'утро',
        'ConfirmMentorConflicts': 'true',
      });
    });

    test(
      'a cluster form: subjects only on create, the centre for SuperAdmin',
      () {
        const form = ClusterForm(
          name: 'Медицина',
          durationInMonth: 10,
          price: 1200,
          status: GroupStatus.active,
          subjectIds: [3, 4],
        );
        final fields = Map.fromEntries(form.toFields(centerId: 5));
        expect(fields['centerId'], '5');
        expect(fields['subjectIds[1]'], '4');
        expect(ClusterFormRules.parsePrice('12,5'), 12.5);
        expect(ClusterFormRules.parsePrice('1 500 000'), 1500000);
        expect(ClusterFormRules.parseDuration('0'), isNull);
        expect(
          CohortFormRules.validTerm(DateTime(2027, 2), DateTime(2027)),
          isFalse,
        );
      },
    );
  });

  group('repositories', () {
    test('the clusters list asks by name, status and centre', () async {
      final adapter = FakeHttpAdapter.json({
        'pageNumber': 1,
        'pageSize': 20,
        'totalPages': 1,
        'totalRecords': 0,
        'data': <Object>[],
      });
      await ClustersRepository(fakeDio(adapter)).getPage(
        pageNumber: 1,
        pageSize: 20,
        search: 'мед',
        status: GroupStatus.active,
        centerId: 5,
      );
      final request = adapter.requests.single;
      expect(request.path, '/Cluster/filter');
      expect(request.queryParameters, {
        'pageNumber': 1,
        'pageSize': 20,
        'Name': 'мед',
        'Status': GroupStatus.active.value,
        'CenterId': 5,
      });
    });

    test('a subject is added to a cluster from the catalog', () async {
      final adapter = FakeHttpAdapter.json({'data': null});
      final repository = ClustersRepository(fakeDio(adapter));
      await repository.addSubject(2, subjectId: 3);
      await repository.removeSubject(2, 3);
      expect(adapter.requests.first.path, '/Cluster/2/subjects');
      expect(adapter.requests.first.data, {'subjectId': 3});
      expect(adapter.requests.last.method, 'DELETE');
      expect(adapter.requests.last.path, '/Cluster/2/subjects/3');
    });

    test('a cluster group is created as form-data', () async {
      final adapter = FakeHttpAdapter.json({'data': null});
      await CohortsRepository(
        fakeDio(adapter),
      ).create(CohortForm(name: 'НЦТ', clusterId: 2, subgroups: [_withDates]));
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/ClusterGroup');
      expect(_fields(request.data)['subgroups[0].dates[0]'], '2027-02-01');
    });

    test('subgroups running out are asked for a week ahead', () async {
      final adapter = FakeHttpAdapter.json({
        'pageNumber': 1,
        'pageSize': 50,
        'totalPages': 1,
        'totalRecords': 2,
        'data': [
          {
            'groupId': 31,
            'clusterGroupId': 15,
            'clusterGroupName': 'Кластер 5',
            'subjectName': 'Физика',
            'mentorName': 'Рустам Назаров',
            'endDate': '2027-02-03',
            'scheduleExpired': true,
            'started': true,
          },
          {'groupId': 32, 'clusterGroupId': 15, 'mentorName': ' '},
        ],
      });

      final found = await ClusterGroupsRepository(fakeDio(adapter))
          .expiringSubgroups();

      final request = adapter.requests.single;
      expect(request.path, '/ClusterGroup/expiring-subgroups');
      expect(request.queryParameters['daysAhead'], 7);
      expect(request.queryParameters, isNot(contains('centerId')));
      expect(found.first.endDate, DateTime(2027, 2, 3));
      expect(found.first.scheduleExpired, isTrue);
      // A bare row stays readable: launched, not expired, no made-up mentor or date.
      expect(found.last.mentorName, isNull);
      expect(found.last.endDate, isNull);
      expect(found.last.scheduleExpired, isFalse);
      expect(found.last.started, isTrue);
    });

    test('lesson dates and students', () async {
      final adapter = FakeHttpAdapter.json({
        'data': {'added': 2, 'insufficientBalance': 1},
      });
      final repository = CohortsRepository(fakeDio(adapter));
      await repository.setLessonDates(
        4,
        120,
        SubgroupDatesPlan(
          lessons: LessonDatesPick(
            dates: {DateTime(2027, 2, 3), DateTime(2027, 2)},
          ),
          start: const TimeOfDay(hour: 9, minute: 0),
          end: const TimeOfDay(hour: 10, minute: 0),
        ),
        confirmMentorConflict: true,
      );
      final students = CohortStudentsRepository(fakeDio(adapter));
      final added = await students.addStudents(4, [15, 16]);
      await students.leave(4, 15, 'переехал');

      final [dates, add, leave] = adapter.requests;
      expect(dates.method, 'PUT');
      expect(dates.path, '/ClusterGroup/4/subgroups/120/lesson-dates');
      expect((dates.data as Map)['dates'], ['2027-02-01', '2027-02-03']);
      expect((dates.data as Map)['confirmMentorConflicts'], isTrue);
      expect(add.path, '/ClusterGroup/4/students');
      expect(add.data, {
        'studentIds': [15, 16],
      });
      expect(added.added, 2);
      expect(added.insufficientBalance, 1);
      expect(leave.path, '/ClusterGroup/4/students/15/leave');
      expect(leave.data, {'reason': 'переехал'});
    });
  });

  group('routes and rights', () {
    test('the web links of cluster groups lead the staff to their screens', () {
      expect(
        staffClusterPath(Role.admin, '/cluster-groups'),
        AppRoutes.cohorts,
      );
      expect(
        staffClusterPath(Role.manager, '/cluster-groups/create'),
        AppRoutes.cohortCreate,
      );
      expect(
        staffClusterPath(Role.admin, '/cluster-groups/4'),
        AppRoutes.cohort(4),
      );
      expect(
        staffClusterPath(Role.admin, '/cluster-groups/4/subgroups/120/journal'),
        AppRoutes.groupJournal(120),
      );
      expect(staffClusterPath(Role.mentor, '/cluster-groups/4'), isNull);
      expect(staffClusterPath(Role.admin, '/groups/4'), isNull);
    });

    test('clusters and the staff cluster groups are for Admin and Manager', () {
      for (final role in [Role.superAdmin, Role.admin, Role.manager]) {
        expect(canAccessPath(role, AppRoutes.clusters), isTrue);
        expect(canAccessPath(role, AppRoutes.cluster(2)), isTrue);
        expect(canAccessPath(role, AppRoutes.cohorts), isTrue);
        expect(canAccessPath(role, AppRoutes.cohortCreate), isTrue);
        expect(canAccessPath(role, AppRoutes.cohort(4)), isTrue);
      }
      for (final role in [Role.mentor, Role.student, Role.user]) {
        expect(canAccessPath(role, AppRoutes.clusters), isFalse);
        expect(canAccessPath(role, AppRoutes.cohorts), isFalse);
        expect(canAccessPath(role, AppRoutes.cohort(4)), isFalse);
      }
    });
  });
}
