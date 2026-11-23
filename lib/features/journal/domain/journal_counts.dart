import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';

/// How many students have which attendance mark in a lesson: the summary strip and the
/// "Save · 9 of 12" label.
class JournalCounts {
  const JournalCounts({
    required this.present,
    required this.absent,
    required this.late,
    required this.excused,
    required this.unmarked,
  });

  /// One status per student; `null` is "not marked".
  factory JournalCounts.of(Iterable<AttendanceStatus?> statuses) {
    var present = 0;
    var absent = 0;
    var late = 0;
    var excused = 0;
    var unmarked = 0;
    for (final status in statuses) {
      switch (status) {
        case AttendanceStatus.present:
          present++;
        case AttendanceStatus.absent:
          absent++;
        case AttendanceStatus.late:
          late++;
        case AttendanceStatus.excused:
          excused++;
        case null:
          unmarked++;
      }
    }
    return JournalCounts(
      present: present,
      absent: absent,
      late: late,
      excused: excused,
      unmarked: unmarked,
    );
  }

  final int present;
  final int absent;
  final int late;
  final int excused;
  final int unmarked;

  int get total => present + absent + late + excused + unmarked;
  int get marked => total - unmarked;
}
