import 'package:nizom_crm_mobile/core/utils/date.dart';

/// `GET /api/Subscription/status` (`nizom-docs/api/centers.md`): the branch's subscription, its
/// students against the limit and its SMS. Admin and Manager only.
class SubscriptionStatus {
  const SubscriptionStatus({
    this.status = active,
    this.expiresAt,
    this.graceUntil,
    this.studentCapacity = 0,
    this.studentsUsed = 0,
    this.smsBalance = 0,
    this.smsLowThreshold = 0,
  });

  factory SubscriptionStatus.fromJson(Map<String, dynamic> json) =>
      SubscriptionStatus(
        status: (json['status'] as num?)?.toInt() ?? active,
        expiresAt: parseDate(json['expiresAt']),
        graceUntil: parseDate(json['graceUntil']),
        studentCapacity: (json['studentCapacity'] as num?)?.toInt() ?? 0,
        studentsUsed: (json['studentsUsed'] as num?)?.toInt() ?? 0,
        smsBalance: (json['smsBalance'] as num?)?.toInt() ?? 0,
        smsLowThreshold: (json['smsLowThreshold'] as num?)?.toInt() ?? 0,
      );

  /// The server's `CenterSubscriptionStatus`.
  static const active = 0;
  static const grace = 1;
  static const readOnly = 2;

  final int status;
  final DateTime? expiresAt;
  final DateTime? graceUntil;

  /// Zero means no limit.
  final int studentCapacity;
  final int studentsUsed;
  final int smsBalance;
  final int smsLowThreshold;

  bool get isGrace => status == grace;
  bool get isReadOnly => status == readOnly;
  bool get isSmsLow => smsBalance <= smsLowThreshold;
  bool get studentLimitReached =>
      studentCapacity > 0 && studentsUsed >= studentCapacity;
  bool get needsAttention =>
      isGrace || isReadOnly || isSmsLow || studentLimitReached;
}
