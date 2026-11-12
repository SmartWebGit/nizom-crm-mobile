import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Text and color of an attendance status. A new status is added here and nowhere else.
extension AttendanceStatusLabel on AttendanceStatus {
  String label(AppLocalizations l10n) => switch (this) {
    AttendanceStatus.present => l10n.attendancePresent,
    AttendanceStatus.absent => l10n.attendanceAbsent,
    AttendanceStatus.late => l10n.attendanceLate,
    AttendanceStatus.excused => l10n.attendanceExcused,
  };

  StatusTone get tone => switch (this) {
    AttendanceStatus.present => StatusTone.success,
    AttendanceStatus.absent => StatusTone.error,
    AttendanceStatus.late => StatusTone.warning,
    AttendanceStatus.excused => StatusTone.neutral,
  };
}
