import 'dart:convert';

import 'package:nizom_crm_mobile/core/permissions/role.dart';

/// Who is signed in, read from the JWT claims (same claims the web decodes in `auth-utils.ts`).
class AuthUser {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.role,
    this.principalId,
    this.email,
    this.centerId,
    this.picturePath,
  });

  /// The account (`User.Id`, claim `UserId`).
  final String id;
  final String fullName;
  final Role role;

  /// The person's own record (claim `nameid`): `Student.Id` for a student, `Mentor.Id` for a
  /// mentor. The routes of a student (`/api/Student/{id}`, `/api/StudentAccounts/student/{id}`)
  /// take this one, never [id] (`nizom-docs/api/students.md` §1).
  final String? principalId;
  final String? email;
  final String? centerId;

  /// Server path of the avatar; turn it into a URL with `Env.fileUrl`.
  final String? picturePath;
}

class AuthSession {
  const AuthSession({required this.token, required this.user, this.expiresAt});

  final String token;
  final AuthUser user;
  final DateTime? expiresAt;

  bool get isExpired {
    final at = expiresAt;
    return at != null && !DateTime.now().toUtc().isBefore(at);
  }
}

/// Reads a JWT without verifying it (the server does that). Returns null for anything that is not
/// a token this app understands, so a corrupt token just means "signed out".
AuthSession? parseJwt(String token) {
  try {
    final parts = token.split('.');
    if (parts.length != 3) return null;

    final json = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
    final claims = jsonDecode(json) as Map<String, dynamic>;

    final role = Role.fromClaim(_firstString(claims['role']));
    if (role == null) return null;

    final exp = claims['exp'];
    final expiresAt = exp is num
        ? DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000, isUtc: true)
        : null;

    return AuthSession(
      token: token,
      expiresAt: expiresAt,
      user: AuthUser(
        id:
            _firstString(claims['UserId']) ??
            _firstString(claims['nameid']) ??
            '',
        fullName:
            _firstString(claims['Fullname']) ??
            _firstString(claims['name']) ??
            '',
        role: role,
        principalId: _firstString(claims['nameid']),
        email: _firstString(claims['email']),
        centerId: _firstString(claims['CenterId']),
        picturePath: _firstString(claims['picture']),
      ),
    );
  } on Object {
    // A broken or foreign token (bad base64, not JSON, wrong types) is simply no session.
    return null;
  }
}

/// A claim may be a string, a number, or a list of those.
String? _firstString(Object? value) {
  if (value is List) return value.isEmpty ? null : _firstString(value.first);
  if (value == null) return null;
  final text = value.toString();
  return text.isEmpty ? null : text;
}
