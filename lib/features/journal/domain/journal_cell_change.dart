import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp.dart';

/// Who changed a student's cell last: [audit] once there is a mark, a grade, a bonus or a comment in
/// it. The server makes the cells of a lesson by itself, so the stamp of an empty one names nobody.
AuditStamp? lastCellChange(
  AuditStamp? audit, {
  required AttendanceStatus? attendance,
  required double? grade,
  required double? bonusPoints,
  required String? comment,
}) =>
    attendance == null &&
        grade == null &&
        bonusPoints == null &&
        comment == null
    ? null
    : audit;
