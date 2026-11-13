import 'package:flutter/widgets.dart';
import 'package:nizom_crm_mobile/features/auth/domain/password_reset_rules.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Form validators of the auth screens: the rules come from [PasswordResetRules], the texts from
/// l10n. Each returns the error text, or `null` when the value is fine (what a `FormField` wants).
abstract final class AuthValidators {
  static FormFieldValidator<String> username(AppLocalizations l10n) {
    return (value) => switch (PasswordResetRules.checkUsername(value)) {
      null => null,
      UsernameIssue.required => l10n.validationUsernameRequired,
      UsernameIssue.tooLong => l10n.validationUsernameTooLong,
    };
  }

  static FormFieldValidator<String> loginPassword(AppLocalizations l10n) {
    return (value) => switch (PasswordResetRules.checkLoginPassword(value)) {
      null => null,
      LoginPasswordIssue.required => l10n.validationPasswordRequired,
      LoginPasswordIssue.tooLong => l10n.validationPasswordTooLong,
    };
  }

  static FormFieldValidator<String> otpCode(AppLocalizations l10n) {
    return (value) => switch (PasswordResetRules.checkOtpCode(value)) {
      null => null,
      OtpCodeIssue.wrongLength => l10n.validationOtpLength,
    };
  }

  static FormFieldValidator<String> newPassword(AppLocalizations l10n) {
    return (value) => switch (PasswordResetRules.checkNewPassword(value)) {
      null => null,
      NewPasswordIssue.tooShort => l10n.validationNewPasswordMin,
      NewPasswordIssue.tooLong => l10n.validationPasswordTooLong,
    };
  }

  /// [password] is read when the form is validated, so it always sees what is typed now.
  static FormFieldValidator<String> passwordConfirmation(
    AppLocalizations l10n,
    String Function() password,
  ) {
    return (value) => PasswordResetRules.passwordsMatch(password(), value)
        ? null
        : l10n.validationPasswordsMismatch;
  }
}
