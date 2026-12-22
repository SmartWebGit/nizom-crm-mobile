import 'package:dio/dio.dart';
import 'package:nizom_crm_mobile/features/auth/data/password_reset_repository.dart';
import 'package:nizom_crm_mobile/features/auth/domain/verify_otp_result.dart';

/// A repository that never touches the network: it records what was asked and throws what the test
/// tells it to.
class FakePasswordResetRepository extends PasswordResetRepository {
  FakePasswordResetRepository() : super(Dio());

  /// One entry per request: `send:<username>`, `verify:<username>:<code>`,
  /// `reset:<token>:<password>:<confirmation>`.
  final List<String> calls = [];

  Object? sendError;
  Object? verifyError;
  Object? resetError;
  String token = 'token-1';

  /// Keeps the code check waiting, as a slow network does.
  Future<void>? beforeVerify;

  @override
  Future<void> sendCode({required String username}) async {
    calls.add('send:$username');
    final error = sendError;
    if (error != null) throw error;
  }

  @override
  Future<VerifyOtpResult> verifyCode({
    required String username,
    required String code,
  }) async {
    calls.add('verify:$username:$code');
    await beforeVerify;
    final error = verifyError;
    if (error != null) throw error;
    return VerifyOtpResult(resetToken: token);
  }

  @override
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    calls.add('reset:$resetToken:$newPassword:$confirmPassword');
    final error = resetError;
    if (error != null) throw error;
  }
}
