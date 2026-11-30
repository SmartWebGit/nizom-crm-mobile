import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cluster_groups_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_subgroup.dart';
import 'package:nizom_crm_mobile/features/groups/data/groups_repository.dart';

import 'support/cluster_samples.dart';

/// Answers every request with [body] and remembers it.
class _FakeServer extends Interceptor {
  _FakeServer(this.body);

  final Object body;
  RequestOptions? asked;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    asked = options;
    handler.resolve(
      Response<Map<String, dynamic>>(
        requestOptions: options,
        statusCode: 200,
        data: body as Map<String, dynamic>,
      ),
    );
  }
}

(Dio, _FakeServer) _server(Map<String, dynamic> body) {
  final server = _FakeServer(body);
  return (Dio()..interceptors.add(server), server);
}

void main() {
  group('ClusterGroup', () {
    test('reads the whole answer', () {
      final cluster = ClusterGroup.fromJson(clusterJson());

      expect(cluster.name, 'Кластер 5');
      expect(cluster.clusterName, 'Медицина');
      expect(cluster.studentCount, 24);
      expect(cluster.subgroupCount, 2);
      expect(cluster.status, GroupStatus.active);
      expect(cluster.startDate?.month, 9);
      expect(cluster.endDate?.day, 31);

      final physics = cluster.subgroups.first;
      expect(physics.groupId, 120);
      expect(physics.subject, 'Физика');
      expect(physics.mentors.map((m) => m.fullName), [
        'Каримов А.',
        'Рахим М.',
      ]);
      expect(physics.lessonDays, {Weekday.monday, Weekday.wednesday});
      expect(physics.byDates, isFalse);
    });

    test('missing fields do not break it', () {
      final cluster = ClusterGroup.fromJson({'id': 1, 'status': 99});
      expect(cluster.name, '');
      expect(cluster.status, isNull);
      expect(cluster.subgroups, isEmpty);
      expect(cluster.subgroupCount, 0);
      expect(cluster.startDate, isNull);
    });

    test('its own subgroups', () {
      final cluster = ClusterGroup.fromJson(clusterJson());
      expect(cluster.subgroupsIn({121, 7}).map((s) => s.groupId), [121]);
      expect(cluster.subgroupsIn(const {}), isEmpty);
    });
  });

  group('ClusterSubgroup', () {
    test('an older answer has only the main teacher', () {
      final subgroup = ClusterSubgroup.fromJson({
        'groupId': 9,
        'name': 'Био',
        'mentorId': 4,
        'mentorName': 'Каримов А.',
        'mentors': <Object>[],
      });
      expect(subgroup.mentors.single.id, 4);
      expect(subgroup.mentors.single.fullName, 'Каримов А.');
      expect(ClusterSubgroup.fromJson({'groupId': 9}).mentors, isEmpty);
    });

    test('without subgroupCount the count comes from the list', () {
      final cluster = ClusterGroup.fromJson({
        'id': 1,
        'subgroups': [
          {'groupId': 1},
          'junk',
          {'groupId': 2},
        ],
      });
      expect(cluster.subgroupCount, 2);
      expect(cluster.subgroups.length, 2);
    });

    test('picked dates come without days of the week', () {
      final subgroup = ClusterSubgroup.fromJson(
        subgroupJson(121, 'Химия')
          ..['lessonDays'] = null
          ..['useExplicitLessonDates'] = true,
      );
      expect(subgroup.byDates, isTrue);
      expect(subgroup.lessonDays, isEmpty);
    });

    test('an answer without the team has the main teacher', () {
      final subgroup = ClusterSubgroup.fromJson(
        subgroupJson(121, 'Химия')..remove('mentors'),
      );
      expect(subgroup.mentors.single.fullName, 'Каримов А.');
    });

    test('a block is over only for a group that was activated', () {
      final over = ClusterSubgroup.fromJson(
        subgroupJson(1, 'A', status: 2, expired: true),
      );
      expect(over.blockOver, isTrue);
      expect(over.notActivated, isFalse);

      final never = ClusterSubgroup.fromJson(
        subgroupJson(1, 'A', status: 1, expired: true),
      );
      expect(never.blockOver, isFalse);
      expect(never.notActivated, isTrue);
    });
  });

  group('requests', () {
    test('the list asks for the subgroups and skips empty filters', () async {
      final (dio, server) = _server({
        'pageNumber': 1,
        'pageSize': 12,
        'totalPages': 1,
        'totalRecords': 1,
        'data': [clusterJson()],
      });
      final page = await ClusterGroupsRepository(dio).getPage(
        pageNumber: 1,
        pageSize: 12,
        name: '',
        status: GroupStatus.completed,
      );

      expect(page.data.single.subgroups, hasLength(2));
      expect(server.asked?.path, '/ClusterGroup/filter');
      expect(server.asked?.queryParameters, {
        'pageNumber': 1,
        'pageSize': 12,
        'expand': true,
        'Status': 2,
      });
    });

    test('one cluster group', () async {
      final (dio, server) = _server({'statusCode': 200, 'data': clusterJson()});
      final cluster = await ClusterGroupsRepository(dio).getById(4);
      expect(server.asked?.path, '/ClusterGroup/4');
      expect(cluster.id, 4);
    });

    test('my groups', () async {
      final (dio, server) = _server({
        'statusCode': 200,
        'data': [
          {'id': 120, 'name': 'Физика', 'isCluster': true},
          {'id': 7, 'name': 'English'},
        ],
      });
      final groups = await GroupsRepository(dio).getMy();
      expect(server.asked?.path, '/Group/my');
      expect(groups.map((group) => group.id), [120, 7]);
    });
  });
}
