/// How money was paid in or given back; values match the backend's `PaymentMethod`
/// (`nizom-docs/api/students.md` §8). Only top-ups and withdrawals have one.
enum PaymentMethod {
  cash(0),
  card(1),
  bankTransfer(2),
  mobile(3),
  other(4);

  const PaymentMethod(this.value);

  final int value;

  /// `null` for a missing or unknown value: the row then shows no method.
  static PaymentMethod? fromValue(Object? value) {
    for (final method in values) {
      if (method.value == value) return method;
    }
    return null;
  }
}
