import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/auth/domain/password_reset_rules.dart';
import 'package:nizom_crm_mobile/features/auth/domain/verify_otp_result.dart';

void main() {
  group('PasswordResetRules.checkUsername', () {
    test('is required, spaces do not count', () {
      expect(PasswordResetRules.checkUsername(null), UsernameIssue.required);
      expect(PasswordResetRules.checkUsername(''), UsernameIssue.required);
      expect(PasswordResetRules.checkUsername('   '), UsernameIssue.required);
    });

    test('is at most 100 characters after trimming', () {
      expect(PasswordResetRules.checkUsername('a' * 100), isNull);
      expect(PasswordResetRules.checkUsername('  ${'a' * 100}  '), isNull);
      expect(
        PasswordResetRules.checkUsername('a' * 101),
        UsernameIssue.tooLong,
      );
    });

    test('accepts a login, an email and a phone', () {
      expect(PasswordResetRules.checkUsername('ivan'), isNull);
      expect(PasswordResetRules.checkUsername('ivan@example.com'), isNull);
      expect(PasswordResetRules.checkUsername('992931234567'), isNull);
    });
  });

  group('PasswordResetRules.checkLoginPassword', () {
    test('is required and at most 128 characters', () {
      expect(
        PasswordResetRules.checkLoginPassword(null),
        LoginPasswordIssue.required,
      );
      expect(
        PasswordResetRules.checkLoginPassword(''),
        LoginPasswordIssue.required,
      );
      expect(PasswordResetRules.checkLoginPassword('a' * 128), isNull);
      expect(
        PasswordResetRules.checkLoginPassword('a' * 129),
        LoginPasswordIssue.tooLong,
      );
    });

    test('a password of spaces is a password', () {
      expect(PasswordResetRules.checkLoginPassword(' '), isNull);
    });
  });

  group('PasswordResetRules.checkOtpCode', () {
    test('wants exactly six characters', () {
      expect(PasswordResetRules.checkOtpCode('123456'), isNull);
      expect(
        PasswordResetRules.checkOtpCode('12345'),
        OtpCodeIssue.wrongLength,
      );
      expect(
        PasswordResetRules.checkOtpCode('1234567'),
        OtpCodeIssue.wrongLength,
      );
      expect(PasswordResetRules.checkOtpCode(null), OtpCodeIssue.wrongLength);
    });
  });

  group('PasswordResetRules.checkNewPassword', () {
    test('is 8 to 128 characters', () {
      expect(
        PasswordResetRules.checkNewPassword(null),
        NewPasswordIssue.tooShort,
      );
      expect(
        PasswordResetRules.checkNewPassword('1234567'),
        NewPasswordIssue.tooShort,
      );
      expect(PasswordResetRules.checkNewPassword('12345678'), isNull);
      expect(PasswordResetRules.checkNewPassword('a' * 128), isNull);
      expect(
        PasswordResetRules.checkNewPassword('a' * 129),
        NewPasswordIssue.tooLong,
      );
    });

    test('is not trimmed: eight spaces are eight characters', () {
      expect(PasswordResetRules.checkNewPassword('        '), isNull);
    });
  });

  group('PasswordResetRules.passwordsMatch', () {
    test('needs the same, non-empty text', () {
      expect(PasswordResetRules.passwordsMatch('abc123', 'abc123'), isTrue);
      expect(PasswordResetRules.passwordsMatch('abc123', 'abc124'), isFalse);
      expect(PasswordResetRules.passwordsMatch('', ''), isFalse);
      expect(PasswordResetRules.passwordsMatch(null, null), isFalse);
      expect(PasswordResetRules.passwordsMatch('abc123', null), isFalse);
    });
  });

  group('VerifyOtpResult.tryParse', () {
    test('reads resetToken from the data object', () {
      final result = VerifyOtpResult.tryParse({
        'resetToken': 'secret-token',
        'message': 'ignored',
      });
      expect(result?.resetToken, 'secret-token');
    });

    test(
      'is null when the token is missing, empty or the data is not an object',
      () {
        expect(VerifyOtpResult.tryParse(null), isNull);
        expect(VerifyOtpResult.tryParse('token'), isNull);
        expect(VerifyOtpResult.tryParse(<String, dynamic>{}), isNull);
        expect(VerifyOtpResult.tryParse({'resetToken': ''}), isNull);
        expect(VerifyOtpResult.tryParse({'resetToken': 42}), isNull);
      },
    );

    test('toString does not print the token', () {
      const result = VerifyOtpResult(resetToken: 'secret-token');
      expect(result.toString(), isNot(contains('secret-token')));
    });
  });
}
