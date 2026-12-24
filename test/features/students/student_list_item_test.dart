import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/students/data/students_repository.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';

import '../../support/fake_http_adapter.dart';

Group _group(int id, {int? clusterGroupId}) => Group.fromJson({
  'id': id,
  'name': 'G$id',
  'clusterGroupId': clusterGroupId,
});

StudentListItem _student(List<Map<String, Object?>> groups) =>
    StudentListItem.fromJson({'id': 52, 'fullName': 'A', 'groups': groups});

void main() {
  group('getPage', () {
    test('asks the filter with the search and reads the page', () async {
      final adapter = FakeHttpAdapter.json({
        'pageNumber': 1,
        'pageSize': 20,
        'totalPages': 1,
        'totalRecords': 1,
        'data': [
          {
            'id': 52,
            'fullName': 'Фаридун Эшонов',
            'imagePath': null,
            'phone': '992900101039',
            'walletBalance': 150.5,
            'groups': [
              {'id': 12, 'name': 'DESIGN 3/1', 'type': 'Group'},
              {'id': 4, 'name': 'К5 1', 'type': 'ClusterGroup'},
            ],
          },
        ],
      });

      final page = await StudentsRepository(fakeDio(adapter))
          .getPage(pageNumber: 1, pageSize: 20, search: 'Фар');

      final request = adapter.requests.single;
      expect(request.path, '/Student/filter');
      expect(request.queryParameters, {
        'pageNumber': 1,
        'pageSize': 20,
        'search': 'Фар',
      });
      final student = page.data.single;
      expect(student.fullName, 'Фаридун Эшонов');
      expect(student.imageUrl, isNull);
      expect(student.phone, '992900101039');
      expect(student.walletBalance, 150.5);
      expect([for (final g in student.groups) g.isCluster], [false, true]);
    });

    test('an empty search is not sent', () async {
      final adapter = FakeHttpAdapter.json({'data': <Object>[]});
      await StudentsRepository(fakeDio(adapter))
          .getPage(pageNumber: 2, pageSize: 20);
      expect(adapter.requests.single.queryParameters.keys, [
        'pageNumber',
        'pageSize',
      ]);
    });
  });

  group('cardGroupId', () {
    test("the mentor's own course group, not another mentor's", () {
      final student = _student([
        {'id': 11, 'name': 'Other', 'type': 'Group'},
        {'id': 12, 'name': 'Mine', 'type': 'Group'},
      ]);
      expect(student.cardGroupId([_group(12)]), 12);
    });

    test("a cohort opens through the mentor's subgroup of it", () {
      final student = _student([
        {'id': 4, 'name': 'К5 1', 'type': 'ClusterGroup'},
      ]);
      expect(
        student.cardGroupId([_group(4), _group(30, clusterGroupId: 4)]),
        30,
      );
    });

    test('no group of the mentor: nothing to open', () {
      final student = _student([
        {'id': 11, 'name': 'Other', 'type': 'Group'},
      ]);
      expect(student.cardGroupId([_group(12)]), isNull);
    });

    test('groups not loaded: the first course group', () {
      final student = _student([
        {'id': 4, 'name': 'К5 1', 'type': 'ClusterGroup'},
        {'id': 11, 'name': 'Other', 'type': 'Group'},
      ]);
      expect(student.cardGroupId(null), 11);
      expect(_student(const []).cardGroupId(null), isNull);
    });
  });
}
