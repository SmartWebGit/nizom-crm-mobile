/// A manual mark on a day of the timesheet (`TimesheetDayStatus`, `nizom-docs/api/timesheet.md`).
/// Only the exceptions to the schedule are stored: a day by the schedule needs no mark.
enum TimesheetDayStatus {
  worked(0),
  absent(1);

  const TimesheetDayStatus(this.value);

  final int value;
}

/// Why a person did not work (`TimesheetAbsenceReason`): for information, money counts the same.
enum TimesheetAbsenceReason {
  sick(0),
  leave(1),
  truancy(2),
  other(3);

  const TimesheetAbsenceReason(this.value);

  final int value;

  /// `null` for no reason or a number of a newer server.
  static TimesheetAbsenceReason? fromValue(Object? value) {
    for (final reason in values) {
      if (reason.value == value) return reason;
    }
    return null;
  }
}
