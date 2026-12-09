import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';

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
}
