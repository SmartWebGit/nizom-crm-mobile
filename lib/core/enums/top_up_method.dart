/// How money came to the desk when a student's wallet is topped up; the backend takes the
/// string (`POST /api/StudentAccounts/topup`, `nizom-docs/api/validation.md` §3.1).
enum TopUpMethod {
  cash('cash'),
  card('card'),
  online('online');

  const TopUpMethod(this.apiValue);

  final String apiValue;
}
