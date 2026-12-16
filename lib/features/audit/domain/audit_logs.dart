import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// One export of a list to a file (`GET /api/Export/logs`).
class ExportLog {
  const ExportLog({
    required this.id,
    required this.exportType,
    this.createdAt,
    this.userName,
    this.userRole,
    this.centerName,
    this.columnCount = 0,
    this.rowCount = 0,
  });

  factory ExportLog.fromJson(Map<String, dynamic> json) {
    final columns = json['columns'];
    return ExportLog(
      id: looseInt(json['id']) ?? 0,
      exportType: trimmedString(json['exportType']),
      createdAt: parseDate(json['createdAt']),
      userName: nonEmptyString(json['userName']),
      userRole: Role.fromClaim(nonEmptyString(json['userRole'])),
      centerName: nonEmptyString(json['centerName']),
      columnCount: columns is List ? columns.length : 0,
      rowCount: looseInt(json['rowCount']) ?? 0,
    );
  }

  final int id;

  /// The export's key (`students`, `cash-operations`, `report-pdf-…`).
  final String exportType;
  final DateTime? createdAt;

  /// `null` — the user was deleted.
  final String? userName;
  final Role? userRole;

  /// `null` — every branch (a SuperAdmin without a filter).
  final String? centerName;
  final int columnCount;
  final int rowCount;
}

/// How a sign-in attempt ended (`result` of `GET /api/Audit/logins`).
enum LoginResult {
  success('Success'),
  wrongPassword('WrongPassword'),
  unknownUser('UnknownUser'),
  deletedUser('DeletedUser'),
  inactive('Inactive'),
  lockedNow('LockedNow'),
  lockedOut('LockedOut'),
  codeRequested('CodeRequested'),
  refreshTokenReused('RefreshTokenReused'),
  refreshTokenReissued('RefreshTokenReissued'),
  pwdChangeWrongOld('PwdChangeWrongOld'),
  pwdChangeLockedNow('PwdChangeLockedNow'),
  pwdChangeLockedOut('PwdChangeLockedOut');

  const LoginResult(this.key);

  final String key;

  static LoginResult? parse(Object? value) {
    for (final result in values) {
      if (result.key == value) return result;
    }
    return null;
  }

  /// Not a failure: a sign-in, a code asked for, a session renewed.
  bool get isOk =>
      this == success || this == codeRequested || this == refreshTokenReissued;
}

/// One sign-in attempt.
class LoginLog {
  const LoginLog({
    required this.id,
    this.occurredAt,
    this.userId,
    this.userName,
    this.login,
    this.centerName,
    this.result,
    this.ipAddress,
    this.userAgent,
  });

  factory LoginLog.fromJson(Map<String, dynamic> json) => LoginLog(
    id: looseInt(json['id']) ?? 0,
    occurredAt: parseDate(json['occurredAt']),
    userId: looseInt(json['userId']),
    userName: nonEmptyString(json['userName']),
    login: nonEmptyString(json['login']),
    centerName: nonEmptyString(json['centerName']),
    result: LoginResult.parse(json['result']),
    ipAddress: nonEmptyString(json['ipAddress']),
    userAgent: nonEmptyString(json['userAgent']),
  );

  final int id;
  final DateTime? occurredAt;

  /// `null` — no such login.
  final int? userId;
  final String? userName;

  /// What was typed as the login.
  final String? login;
  final String? centerName;
  final LoginResult? result;
  final String? ipAddress;
  final String? userAgent;
}
