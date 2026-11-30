/// Status of a salary month; values match the backend's `PayrollStatus` (`api/my-payroll.md`).
enum PayrollStatus {
  draft(0),
  calculated(1),
  approved(2),
  paid(3),
  cancelled(4);

  const PayrollStatus(this.value);

  final int value;

  /// An unknown or missing value reads as a draft: nothing to pay or to open yet.
  static PayrollStatus fromValue(Object? value) {
    for (final status in values) {
      if (status.value == value) return status;
    }
    return draft;
  }

  /// The backend gives a payslip only for an approved or a paid month (others answer 404).
  bool get hasPayslip => this == approved || this == paid;
}
