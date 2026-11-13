/// Backend error `code`s of the auth endpoints (`nizom-docs/api/auth.md`). One place, so the error
/// texts and the reset flow compare against the same strings.
abstract final class AuthErrorCodes {
  /// `429` on login: 5 wrong passwords in a row, the account is closed for 15 minutes.
  static const accountLockedOut = 'ACCOUNT_LOCKED_OUT';

  /// `400` on reset-password: the reset token is wrong, already used or expired. Go back to step 1.
  static const resetTokenInvalid = 'RESET_TOKEN_INVALID';
}
