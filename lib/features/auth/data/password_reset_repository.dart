import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/auth/domain/verify_otp_result.dart';
import 'package:nizom_crm_mobile/shared/models/api_response.dart';

final passwordResetRepositoryProvider = Provider<PasswordResetRepository>(
  (ref) => PasswordResetRepository(ref.watch(publicDioProvider)),
);

/// The three anonymous steps of "forgot password" (`nizom-docs/api/auth.md`). They go through the
/// public Dio client: there is no token yet, and a 401 here must not log anyone out.
///
/// Failures come back as an [ApiException]; the screens turn it into a text by kind and `code`
/// (`auth_error_message.dart`), never by the backend's raw message.
class PasswordResetRepository {
  PasswordResetRepository(this._publicDio);

  final Dio _publicDio;

  /// `POST /api/Account/send-otp`. The backend answers 200 even when the user has no phone, so a
  /// success only means "if there is a phone, an SMS is on its way".
  Future<void> sendCode({required String username}) {
    return guardApi(() async {
      await _publicDio.post<Object?>(
        '/Account/send-otp',
        data: {'username': username},
      );
    });
  }

  /// `POST /api/Account/verify-otp` → the one-time reset token.
  Future<VerifyOtpResult> verifyCode({
    required String username,
    required String code,
  }) {
    return guardApi(() async {
      final response = await _publicDio.post<Map<String, dynamic>>(
        '/Account/verify-otp',
        data: {'username': username, 'otpCode': code},
      );
      final body = response.data;
      if (body == null) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }

      final result = ApiResponse<VerifyOtpResult?>.fromJson(
        body,
        VerifyOtpResult.tryParse,
      ).data;
      if (result == null) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }
      return result;
    });
  }

  /// `POST /api/Account/reset-password`. A wrong, used or expired token is a `400` with code
  /// `RESET_TOKEN_INVALID`.
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) {
    return guardApi(() async {
      await _publicDio.post<Object?>(
        '/Account/reset-password',
        data: {
          'resetToken': resetToken,
          'newPassword': newPassword,
          'confirmPassword': confirmPassword,
        },
      );
    });
  }
}
