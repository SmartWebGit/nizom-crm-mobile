/// What a payroll contract pays for; values match the backend's `PayrollComponentKind`
/// (`nizom-docs/api/payroll-contracts.md`, §1).
enum PayrollComponentKind {
  fixed(0),
  daily(1),
  hourly(2),
  perLesson(3),
  perGroup(4),
  percentage(5);

  const PayrollComponentKind(this.value);

  final int value;

  /// `null` for a number the app does not know (a newer server): such a line is dropped.
  static PayrollComponentKind? fromValue(Object? value) {
    for (final kind in values) {
      if (kind.value == value) return kind;
    }
    return null;
  }

  /// An employee's contract has only a salary, a day rate and an hour rate.
  bool get forEmployee => value <= hourly.value;

  /// The rate is a share (0–100] and not money.
  bool get isPercent => this == percentage;

  /// Only a salary can follow the days worked.
  bool get hasWorkedDaysMode => this == fixed;
}
