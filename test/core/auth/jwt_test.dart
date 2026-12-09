import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';

String _b64(Map<String, Object?> map) =>
    base64Url.encode(utf8.encode(jsonEncode(map))).replaceAll('=', '');

String _token(Map<String, Object?> claims) =>
    '${_b64({'alg': 'none'})}.${_b64(claims)}.sig';

void main() {
  test('reads user and role from claims', () {
    final exp =
        DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
        1000;
    final session = parseJwt(
      _token({
        'UserId': '7',
        'Fullname': 'Али Валиев',
        'role': 'Mentor',
        'CenterId': '3',
        'exp': exp,
      }),
    );
    expect(session, isNotNull);
    expect(session!.user.id, '7');
    expect(session.user.fullName, 'Али Валиев');
    expect(session.user.role, Role.mentor);
    expect(session.user.centerId, '3');
    expect(session.isExpired, isFalse);
  });

  test('keeps the student record apart from the account', () {
    final session = parseJwt(
      _token({'nameid': '52', 'UserId': '118', 'role': 'Student'}),
    );
    expect(session!.user.id, '118');
    expect(session.user.principalId, '52');
  });

  test('marks an old token as expired', () {
    final session = parseJwt(
      _token({'UserId': '1', 'role': 'Admin', 'exp': 1000}),
    );
    expect(session!.isExpired, isTrue);
  });

  test('returns null for garbage or an unknown role', () {
    expect(parseJwt('not-a-token'), isNull);
    expect(parseJwt(_token({'UserId': '1', 'role': 'Hacker'})), isNull);
  });
}
