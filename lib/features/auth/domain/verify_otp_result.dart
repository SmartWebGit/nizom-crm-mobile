/// `data` of `POST /api/Account/verify-otp` (`nizom-docs/api/auth.md`): `{ resetToken, message }`.
///
/// The token lives 10 minutes and works once. It is kept in memory only (never saved, never
/// logged), which is why [toString] hides it. The backend's `message` is not used: it is not
/// localized.
class VerifyOtpResult {
  const VerifyOtpResult({required this.resetToken});

  /// `null` when [data] is not an object with a non-empty `resetToken`; the repository turns that
  /// into an error.
  static VerifyOtpResult? tryParse(Object? data) {
    if (data is! Map) return null;
    final token = data['resetToken'];
    if (token is! String || token.isEmpty) return null;
    return VerifyOtpResult(resetToken: token);
  }

  final String resetToken;

  @override
  String toString() => 'VerifyOtpResult(resetToken: <hidden>)';
}
