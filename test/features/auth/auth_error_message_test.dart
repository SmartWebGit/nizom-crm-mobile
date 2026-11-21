import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/features/auth/domain/auth_error_codes.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_error_message.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

ApiException _error(
  ApiErrorKind kind, {
  int? status,
  String? code,
  String? message = 'RAW BACKEND TEXT',
}) {
  return ApiException(
    kind: kind,
    statusCode: status,
    code: code,
    serverMessage: message,
  );
}

void main() {
  final l10n = AppLocalizationsRu();

  String text(ApiException error, AuthErrorScope scope) =>
      authErrorMessage(l10n, error, scope);

  group('login', () {
    const scope = AuthErrorScope.login;

    test('400 and 404 are "wrong login or password"', () {
      expect(
        text(_error(ApiErrorKind.badRequest, status: 400), scope),
        l10n.authLoginError,
      );
      expect(
        text(_error(ApiErrorKind.notFound, status: 404), scope),
        l10n.authLoginError,
      );
    });

    test('403 is an inactive account', () {
      expect(
        text(_error(ApiErrorKind.forbidden, status: 403), scope),
        l10n.authErrorAccountInactive,
      );
    });

    test('429 with ACCOUNT_LOCKED_OUT is a lockout', () {
      final error = _error(
        ApiErrorKind.tooManyRequests,
        status: 429,
        code: AuthErrorCodes.accountLockedOut,
      );
      expect(text(error, scope), l10n.authErrorAccountLocked);
    });

    test('429 without a code is the IP limit', () {
      expect(
        text(_error(ApiErrorKind.tooManyRequests, status: 429), scope),
        l10n.authErrorTooManyRequests,
      );
    });
  });

  group('send code', () {
    const scope = AuthErrorScope.sendCode;

    test('404 is "user not found", 429 is "too often"', () {
      expect(
        text(_error(ApiErrorKind.notFound, status: 404), scope),
        l10n.authErrorUserNotFound,
      );
      expect(
        text(_error(ApiErrorKind.tooManyRequests, status: 429), scope),
        l10n.authErrorSendCodeTooOften,
      );
    });
  });

  group('verify code', () {
    const scope = AuthErrorScope.verifyCode;

    test('400 is a wrong or expired code', () {
      expect(
        text(_error(ApiErrorKind.badRequest, status: 400), scope),
        l10n.authErrorCodeInvalid,
      );
    });

    test('404 is "user not found", 429 is "too many attempts"', () {
      expect(
        text(_error(ApiErrorKind.notFound, status: 404), scope),
        l10n.authErrorUserNotFound,
      );
      expect(
        text(_error(ApiErrorKind.tooManyRequests, status: 429), scope),
        l10n.authErrorCodeTooManyAttempts,
      );
    });
  });

  group('reset password', () {
    const scope = AuthErrorScope.resetPassword;

    test('RESET_TOKEN_INVALID is an expired session', () {
      final error = _error(
        ApiErrorKind.badRequest,
        status: 400,
        code: AuthErrorCodes.resetTokenInvalid,
      );
      expect(text(error, scope), l10n.authErrorResetSessionExpired);
    });

    test('a 400 without a code is a rejected password', () {
      expect(
        text(_error(ApiErrorKind.badRequest, status: 400), scope),
        l10n.authErrorPasswordRejected,
      );
    });

    test('429 is "too many requests"', () {
      expect(
        text(_error(ApiErrorKind.tooManyRequests, status: 429), scope),
        l10n.authErrorTooManyRequests,
      );
    });
  });

  group('any scope', () {
    test('a lockout wins over the scope', () {
      final error = _error(
        ApiErrorKind.tooManyRequests,
        status: 429,
        code: AuthErrorCodes.accountLockedOut,
      );
      for (final scope in AuthErrorScope.values) {
        expect(text(error, scope), l10n.authErrorAccountLocked);
      }
    });

    test('network and server problems have their own texts', () {
      for (final scope in AuthErrorScope.values) {
        expect(
          text(_error(ApiErrorKind.noConnection), scope),
          l10n.errorNoConnection,
        );
        expect(
          text(_error(ApiErrorKind.server, status: 500), scope),
          l10n.errorServer,
        );
        expect(
          text(_error(ApiErrorKind.badGateway, status: 502), scope),
          l10n.errorBadGateway,
        );
        expect(
          text(_error(ApiErrorKind.serviceUnavailable, status: 503), scope),
          l10n.errorServiceUnavailable,
        );
      }
    });

    test('an unknown status shows the status, an unknown error a dash', () {
      expect(
        text(_error(ApiErrorKind.unknown, status: 418), AuthErrorScope.login),
        l10n.errorUnknown('418'),
      );
      expect(
        authErrorMessage(l10n, StateError('x'), AuthErrorScope.login),
        l10n.errorUnknown('—'),
      );
    });

    test('the backend text is never shown', () {
      for (final scope in AuthErrorScope.values) {
        for (final kind in ApiErrorKind.values) {
          expect(
            text(_error(kind, status: 400), scope),
            isNot(contains('RAW BACKEND TEXT')),
          );
        }
      }
    });
  });

  group('isWrongCredentials', () {
    test('is true only when the typed login or password was refused', () {
      expect(isWrongCredentials(_error(ApiErrorKind.badRequest)), isTrue);
      expect(isWrongCredentials(_error(ApiErrorKind.notFound)), isTrue);
      expect(isWrongCredentials(_error(ApiErrorKind.noConnection)), isFalse);
      expect(isWrongCredentials(_error(ApiErrorKind.server)), isFalse);
      expect(isWrongCredentials(_error(ApiErrorKind.tooManyRequests)), isFalse);
      expect(isWrongCredentials(StateError('not an api error')), isFalse);
    });
  });
}
