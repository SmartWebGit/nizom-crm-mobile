import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status.dart';
import 'package:nizom_crm_mobile/core/enums/knowledge_level.dart';
import 'package:nizom_crm_mobile/core/enums/preferred_time.dart';
import 'package:nizom_crm_mobile/features/candidates/data/candidates_repository.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate_form.dart';

import '../../support/fake_http_adapter.dart';

void main() {
  test('the list asks by status, name and branch', () async {
    final adapter = FakeHttpAdapter.json({
      'pageNumber': 1,
      'pageSize': 12,
      'totalPages': 1,
      'totalRecords': 1,
      'data': [
        {'id': 77, 'fullName': 'Фарход', 'status': 1},
      ],
    });

    final page = await CandidatesRepository(fakeDio(adapter)).page(
      pageNumber: 1,
      pageSize: 12,
      status: CandidateStatus.fresh,
      search: 'Фар',
      centerId: 3,
    );

    final request = adapter.requests.single;
    expect(request.path, '/candidates');
    expect(request.queryParameters, {
      'pageNumber': 1,
      'pageSize': 12,
      'status': 1,
      'fullName': 'Фар',
      'centerId': 3,
    });
    expect(page.data.single.id, 77);
  });

  test('all statuses and no search send no filter', () async {
    final adapter = FakeHttpAdapter.json({'data': <Object>[]});

    await CandidatesRepository(fakeDio(adapter))
        .page(pageNumber: 2, pageSize: 12);

    expect(adapter.requests.single.queryParameters, {
      'pageNumber': 2,
      'pageSize': 12,
    });
  });

  test('a status goes by PATCH', () async {
    final adapter = FakeHttpAdapter.json({'statusCode': 200});

    await CandidatesRepository(fakeDio(adapter))
        .setStatus(77, CandidateStatus.contacted);

    final request = adapter.requests.single;
    expect(request.method, 'PATCH');
    expect(request.path, '/candidates/77/status');
    expect(request.data, {'status': 2});
  });

  test('a new application leaves out what was not filled in', () async {
    final adapter = FakeHttpAdapter.json({'statusCode': 201}, statusCode: 201);

    await CandidatesRepository(fakeDio(adapter)).create(
      const CandidateForm(
        fullName: ' Зарина ',
        phone: '+992 90 000-11-11',
        age: 15,
        preferredTime: PreferredTime.morning,
        knowledgeLevel: KnowledgeLevel.beginner,
        lessonTime: '  ',
      ),
      centerId: 3,
    );

    final request = adapter.requests.single;
    expect(request.path, '/candidates/public');
    expect(request.data, {
      'centerId': 3,
      'fullName': 'Зарина',
      'phoneNumber': '+992900001111',
      'age': 15,
      'preferredTime': 1,
      'knowledgeLevel': 1,
    });
  });

  test('a full application sends everything the web does', () async {
    final adapter = FakeHttpAdapter.json({'statusCode': 201}, statusCode: 201);

    await CandidatesRepository(fakeDio(adapter)).create(
      const CandidateForm(
        fullName: 'Зарина Саидова',
        phone: '900001111',
        age: 15,
        preferredTime: PreferredTime.evening,
        knowledgeLevel: KnowledgeLevel.advanced,
        parentPhone: '+992 (90) 000-22-22',
        courseId: 9,
        lessonTime: 'Вт/Чт в 16:00 ',
        howFoundUs: 'друзья',
        notes: 'хочет в группу к сестре',
      ),
      centerId: 3,
    );

    expect(adapter.requests.single.data, {
      'centerId': 3,
      'fullName': 'Зарина Саидова',
      'phoneNumber': '900001111',
      'parentPhoneNumber': '+992900002222',
      'age': 15,
      'courseId': 9,
      'preferredTime': 3,
      'knowledgeLevel': 3,
      'lessonTime': 'Вт/Чт в 16:00',
      'howFoundUs': 'друзья',
      'notes': 'хочет в группу к сестре',
    });
  });
}
