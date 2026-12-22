/// How a student's month stands in a cluster group or subgroup (`paymentState`,
/// `nizom-docs/api/clusters.md` §18). Unlike `paymentStatus`, it tells "charged, not due yet" from
/// "paid".
enum PaymentState {
  paid('Paid'),
  awaiting('AwaitingPayment'),
  overdue('Overdue');

  const PaymentState(this.apiValue);

  final String apiValue;

  /// `null` for a course group, hidden finances or a value of a newer server: no mark then.
  static PaymentState? fromValue(Object? value) {
    for (final state in values) {
      if (state.apiValue == value) return state;
    }
    return null;
  }
}
