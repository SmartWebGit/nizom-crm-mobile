import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/student/data/student_repository.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';

import '../../support/fake_http_adapter.dart';

int? _studentId(AuthUser? user) {
  final container = ProviderContainer(
    overrides: [currentUserProvider.overrideWithValue(user)],
  );
  addTearDown(container.dispose);
  return container.read(selfStudentIdProvider);
}

void main() {
  test('the student id is the nameid of the token, not the account', () {
    const user = AuthUser(
      id: '118',
      principalId: '52',
      fullName: 'Фаридун Эшонов',
      role: Role.student,
    );
    expect(_studentId(user), 52);
  });

  test('no student id without the nameid or for another role', () {
    expect(
      _studentId(
        const AuthUser(id: '118', fullName: 'Без записи', role: Role.student),
      ),
      isNull,
    );
    expect(
      _studentId(
        const AuthUser(
          id: '7',
          principalId: '3',
          fullName: 'Ментор',
          role: Role.mentor,
        ),
      ),
      isNull,
    );
    expect(_studentId(null), isNull);
  });

  test('a group keeps its own newest lessons, five at most', () async {
    final adapter = FakeHttpAdapter.json({
      'statusCode': 200,
      'data': [
        for (var day = 9; day >= 1; day--)
          {
            'date': '2026-12-0$day',
            'groupId': day.isEven ? 8 : 5,
            'groupName': day.isEven ? 'Математика' : 'Английский B1',
            'topic': 'Тема $day',
          },
        for (var day = 1; day <= 4; day++)
          {
            'date': '2026-11-2$day',
            'groupId': 5,
            'groupName': 'Английский B1',
            'topic': 'Ноябрь $day',
          },
      ],
    });
    final container = ProviderContainer(
      overrides: [
        selfStudentIdProvider.overrideWithValue(52),
        studentRepositoryProvider.overrideWithValue(
          StudentRepository(fakeDio(adapter)),
        ),
      ],
    );
    addTearDown(container.dispose);

    final lessons = await container.read(studentGroupLessonsProvider(5).future);

    expect(adapter.requests.single.path, '/Student/52/recent-lessons');
    expect(adapter.requests.single.queryParameters, {
      'limit': StudentRepository.maxLessons,
    });
    expect(lessons.map((lesson) => lesson.topic), [
      'Тема 9',
      'Тема 7',
      'Тема 5',
      'Тема 3',
      'Тема 1',
    ]);
  });

  test('no group lessons without a student', () async {
    final container = ProviderContainer(
      overrides: [selfStudentIdProvider.overrideWithValue(null)],
    );
    addTearDown(container.dispose);

    expect(
      await container.read(studentGroupLessonsProvider(5).future),
      isEmpty,
    );
  });
}
