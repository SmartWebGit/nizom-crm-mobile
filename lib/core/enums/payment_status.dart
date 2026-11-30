/// A student's payment status; values match the backend's `PaymentStatus` (`api/centers.md`):
/// a failed payment, a paid one, one that waits for the money.
enum PaymentStatus {
  failed(0),
  paid(1),
  pending(2);

  const PaymentStatus(this.value);

  final int value;

  /// `null` for a missing or unknown value: the screen then simply shows no payment mark.
  static PaymentStatus? fromValue(Object? value) {
    for (final status in values) {
      if (status.value == value) return status;
    }
    return null;
  }
}
