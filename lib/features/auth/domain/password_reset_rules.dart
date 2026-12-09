/// What is wrong with a username (login, email or phone).
enum UsernameIssue { required, tooLong }

/// What is wrong with the password typed on the login screen.
enum LoginPasswordIssue { required, tooLong }

/// What is wrong with a new password.
enum NewPasswordIssue { tooShort, tooLong }

/// What is wrong with the code from the SMS.
enum OtpCodeIssue { wrongLength }

/// Limits of the auth endpoints (`nizom-docs/api/auth.md`, the validation table) and the pure
/// checks built on them. Texts for the issues live in `presentation/auth_validators.dart`.
abstract final class PasswordResetRules {
  static const usernameMaxLength = 100;
  static const passwordMaxLength = 128;

  /// Since 2026-12-07 (`nizom-docs/changes/2026-12-07-password-policy.md`); the login itself
  /// checks no length, so older, shorter passwords still sign in.
  static const newPasswordMinLength = 8;
  static const otpLength = 6;

  /// A new code can be requested not more often than once in 60 seconds (the backend enforces it,
  /// the app only shows the countdown).
  static const resendCooldownSeconds = 60;

  static UsernameIssue? checkUsername(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return UsernameIssue.required;
    if (text.length > usernameMaxLength) return UsernameIssue.tooLong;
    return null;
  }

  /// Only "not empty and not absurdly long": the backend decides whether it is the right one.
  static LoginPasswordIssue? checkLoginPassword(String? value) {
    final length = (value ?? '').length;
    if (length == 0) return LoginPasswordIssue.required;
    if (length > passwordMaxLength) return LoginPasswordIssue.tooLong;
    return null;
  }

  static OtpCodeIssue? checkOtpCode(String? value) {
    return (value ?? '').length == otpLength ? null : OtpCodeIssue.wrongLength;
  }

  /// Passwords are not trimmed: spaces are part of a password.
  static NewPasswordIssue? checkNewPassword(String? value) {
    final length = (value ?? '').length;
    if (length < newPasswordMinLength) return NewPasswordIssue.tooShort;
    if (length > passwordMaxLength) return NewPasswordIssue.tooLong;
    return null;
  }

  static bool passwordsMatch(String? password, String? confirmation) {
    return (confirmation ?? '').isNotEmpty && password == confirmation;
  }
}
