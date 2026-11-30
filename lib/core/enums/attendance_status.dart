/// Attendance of one student at one lesson; values match the backend's `AttendanceStatus`
/// (`nizom-docs/api/journal.md`). "Not marked" is `null`, not a value of this enum.
enum AttendanceStatus {
  present(0),
  absent(1),
  late(2),
  excused(3);

  const AttendanceStatus(this.value);

  final int value;

  /// `null` for "not marked" and for a value this app does not know.
  static AttendanceStatus? fromValue(Object? value) {
    for (final status in values) {
      if (status.value == value) return status;
    }
    return null;
  }

  /// Next state when the mentor taps the chip: Mark → Present → Late → Absent → Excused → Present.
  ///
  /// The cycle never returns to "not marked": the journal API treats `attendanceStatus: null` as
  /// "do not change", so an already saved mark cannot be cleared.
  static AttendanceStatus next(AttendanceStatus? current) => switch (current) {
    null => present,
    present => late,
    late => absent,
    absent => excused,
    excused => present,
  };
}

/// Who may get a grade and bonus points at a lesson.
extension AttendanceGrading on AttendanceStatus? {
  /// Only a marked student who came (present, late, excused): an absent or not marked one has no
  /// grade, as on the web.
  bool get allowsGrade => this != null && this != AttendanceStatus.absent;
}
