import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/features/home/data/mentor_today_repository.dart';

import '../../support/fake_http_adapter.dart';

void main() {
  group('todayLessons', () {
    test('reads the items of the day with substitution and held', () async {
      final adapter = FakeHttpAdapter.json({
        'statusCode': 200,
        'data': {
          'date': '2026-11-07T00:00:00',
          'summary': {'totalLessons': 2},
          'items': [
            {
              'lessonId': 9921,
              'groupId': 41,
              'groupName': 'English A1',
              'mentorId': 17,
              'scheduledMentorId': 12,
              'scheduledMentorName': 'Шариф Каримов',
              'isUnplanned': false,
              'classroomName': 'Кабинет 204',
              'lessonDate': '2026-11-07T00:00:00',
              'startTime': '09:00:00',
              'endTime': '10:30:00',
              'isHeld': true,
              'heldSource': 0,
            },
            {'lessonId': 9922, 'groupId': 42, 'scheduledMentorName': ' '},
          ],
        },
      });

      final lessons = await MentorTodayRepository(fakeDio(adapter))
          .todayLessons();

      expect(adapter.requests.single.path, '/Dashboard/today-lessons');
      expect(lessons, hasLength(2));
      final first = lessons.first;
      expect(first.isSubstitution, isTrue);
      expect(first.scheduledMentorName, 'Шариф Каримов');
      expect(first.isHeld, isTrue);
      expect(first.lessonDate, DateTime(2026, 11, 7));
      final bare = lessons.last;
      expect(bare.isSubstitution, isFalse);
      expect(bare.scheduledMentorName, isNull);
      expect(bare.isHeld, isFalse);
      expect(bare.startTime, '');
    });

    test('no data is an empty day', () async {
      final adapter = FakeHttpAdapter.json({'statusCode': 200, 'data': null});
      expect(
        await MentorTodayRepository(fakeDio(adapter)).todayLessons(),
        isEmpty,
      );
    });

    test('a refusal is an ApiException', () async {
      final adapter = FakeHttpAdapter.json({
        'message': 'no mentor',
      }, statusCode: 403);
      await expectLater(
        MentorTodayRepository(fakeDio(adapter)).todayLessons(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.forbidden,
          ),
        ),
      );
    });
  });

  group('unmarkedLessons', () {
    test('reads the first page and the total', () async {
      final adapter = FakeHttpAdapter.json({
        'statusCode': 200,
        'data': [
          {
            'lessonId': 4773,
            'lessonDate': '2026-12-02',
            'groupId': 94,
            'groupName': 'Математика 9 класс',
            'mentorId': 45,
            'studentsCount': 10,
            'isUnplanned': true,
          },
        ],
        'pageNumber': 1,
        'pageSize': 10,
        'totalPages': 1,
        'totalRecords': 7,
      });

      final unmarked = await MentorTodayRepository(fakeDio(adapter))
          .unmarkedLessons();

      final request = adapter.requests.single;
      expect(request.path, '/Journal/unmarked-lessons');
      expect(request.queryParameters, {
        'pageNumber': 1,
        'pageSize': MentorTodayRepository.unmarkedPageSize,
      });
      expect(unmarked.total, 7);
      final lesson = unmarked.lessons.single;
      expect(lesson.lessonDate, DateTime(2026, 12, 2));
      expect(lesson.groupName, 'Математика 9 класс');
      expect(lesson.isUnplanned, isTrue);
    });

    test('a total shorter than the rows counts the rows', () async {
      final adapter = FakeHttpAdapter.json({
        'statusCode': 200,
        'data': [
          {'lessonId': 1, 'lessonDate': '2026-12-08', 'groupId': 1},
          {'lessonId': 2, 'lessonDate': '2026-12-07', 'groupId': 2},
        ],
        'totalRecords': 0,
      });
      final unmarked = await MentorTodayRepository(fakeDio(adapter))
          .unmarkedLessons();
      expect(unmarked.total, 2);
    });
  });
}
