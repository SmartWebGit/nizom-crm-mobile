import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Text, color and sound of an attendance status. A new status is added here and nowhere else.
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

  /// The better the mark, the higher the note: a wrong key is heard without looking.
  AppSound get sound => switch (this) {
    AttendanceStatus.present => AppSound.on,
    AttendanceStatus.late => AppSound.late,
    AttendanceStatus.excused => AppSound.off,
    AttendanceStatus.absent => AppSound.absent,
  };
}
