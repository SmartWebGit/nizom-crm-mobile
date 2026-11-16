import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/features/auth/data/password_reset_repository.dart';
import 'package:nizom_crm_mobile/features/auth/domain/auth_error_codes.dart';
import 'package:nizom_crm_mobile/features/auth/domain/password_reset_rules.dart';
import 'package:nizom_crm_mobile/features/auth/domain/verify_otp_result.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_error_message.dart';

/// The three screens of "forgot password". One route, one state: the step is data, not a route.
enum PasswordResetStep { username, code, newPassword }

/// An error together with the place it happened in, so the text can be chosen when it is drawn
/// (and follows the app language).
class PasswordResetFailure {
  const PasswordResetFailure(this.error, this.scope);

  final ApiException error;
  final AuthErrorScope scope;
}

class PasswordResetState {
  const PasswordResetState({
    this.step = PasswordResetStep.username,
    this.username = '',
    this.resetToken,
    this.submitting = false,
    this.failure,
    this.resendSeconds = 0,
  });

  final PasswordResetStep step;

  /// What the person typed on step 1 (trimmed). Shown on step 2 and used to resend the code.
  final String username;

  /// The one-time token from step 2. Memory only: never saved, never logged.
  final String? resetToken;
  final bool submitting;
  final PasswordResetFailure? failure;

  /// Seconds left until a new code may be requested; `0` means "now".
  final int resendSeconds;

  PasswordResetState copyWith({
    PasswordResetStep? step,
    String? username,
    String? resetToken,
    bool clearResetToken = false,
    bool? submitting,
    PasswordResetFailure? failure,
    bool clearFailure = false,
    int? resendSeconds,
  }) {
    return PasswordResetState(
      step: step ?? this.step,
      username: username ?? this.username,
      resetToken: clearResetToken ? null : (resetToken ?? this.resetToken),
      submitting: submitting ?? this.submitting,
      failure: clearFailure ? null : (failure ?? this.failure),
      resendSeconds: resendSeconds ?? this.resendSeconds,
    );
  }
}

final passwordResetControllerProvider =
    NotifierProvider.autoDispose<PasswordResetController, PasswordResetState>(
      PasswordResetController.new,
    );

/// Drives "forgot password": send the code, check it, set the new password. Every action returns
/// whether it worked, so the screen can react (clear a field, show a snackbar, leave) without the
/// state having to carry one-off events.
class PasswordResetController extends AutoDisposeNotifier<PasswordResetState> {
  Timer? _cooldown;
  bool _disposed = false;

  @override
  PasswordResetState build() {
    ref.onDispose(() {
      _disposed = true;
      _cooldown?.cancel();
    });
    return const PasswordResetState();
  }

  PasswordResetRepository get _repository =>
      ref.read(passwordResetRepositoryProvider);

  /// Step 1: ask for an SMS code.
  Future<bool> sendCode(String username) async {
    if (state.submitting) return false;
    final name = username.trim();
    state = state.copyWith(submitting: true, clearFailure: true);
    try {
      await _repository.sendCode(username: name);
    } on Object catch (error) {
      _fail(error, AuthErrorScope.sendCode);
      return false;
    }
    if (_disposed) return false;

    state = state.copyWith(
      step: PasswordResetStep.code,
      username: name,
      submitting: false,
      clearFailure: true,
    );
    _startCooldown();
    return true;
  }

  /// Step 2: ask for a new code (after the countdown).
  Future<bool> resendCode() async {
    if (state.step != PasswordResetStep.code ||
        state.submitting ||
        state.resendSeconds > 0) {
      return false;
    }
    state = state.copyWith(submitting: true, clearFailure: true);
    try {
      await _repository.sendCode(username: state.username);
    } on Object catch (error) {
      _fail(error, AuthErrorScope.sendCode);
      // "Too often": the backend is counting too, so count along instead of letting taps through.
      if (!_disposed && _isTooManyRequests(error)) _startCooldown();
      return false;
    }
    if (_disposed) return false;

    state = state.copyWith(submitting: false, clearFailure: true);
    _startCooldown();
    return true;
  }

  /// Step 2: check the code. On success the reset token is kept and the step moves on.
  Future<bool> verifyCode(String otp) async {
    if (state.step != PasswordResetStep.code || state.submitting) return false;
    state = state.copyWith(submitting: true, clearFailure: true);
    final VerifyOtpResult result;
    try {
      result = await _repository.verifyCode(
        username: state.username,
        code: otp.trim(),
      );
    } on Object catch (error) {
      _fail(error, AuthErrorScope.verifyCode);
      // Too many wrong tries burn the code: a new one may be asked for at once, like on the web.
      if (!_disposed && _isTooManyRequests(error)) {
        _stopCooldown();
        state = state.copyWith(resendSeconds: 0);
      }
      return false;
    }
    if (_disposed) return false;

    _stopCooldown();
    state = state.copyWith(
      step: PasswordResetStep.newPassword,
      resetToken: result.resetToken,
      submitting: false,
      clearFailure: true,
      resendSeconds: 0,
    );
    return true;
  }

  /// Step 3: set the new password. A dead token (wrong, used or expired) sends the person back to
  /// step 1 with a message.
  Future<bool> resetPassword({
    required String newPassword,
    required String confirmPassword,
  }) async {
    final token = state.resetToken;
    if (state.step != PasswordResetStep.newPassword ||
        state.submitting ||
        token == null) {
      return false;
    }
    state = state.copyWith(submitting: true, clearFailure: true);
    try {
      await _repository.resetPassword(
        resetToken: token,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
    } on Object catch (error) {
      if (_disposed) return false;
      if (_isResetTokenInvalid(error)) {
        _restartFromUsername(error as ApiException);
      } else {
        _fail(error, AuthErrorScope.resetPassword);
      }
      return false;
    }
    if (_disposed) return false;

    state = state.copyWith(
      submitting: false,
      clearResetToken: true,
      clearFailure: true,
    );
    return true;
  }

  /// One step back. From step 1 the screen itself closes. The code and the token are spent by
  /// then, so going back always lands on step 1.
  void back() {
    if (state.submitting || state.step == PasswordResetStep.username) return;
    _stopCooldown();
    state = state.copyWith(
      step: PasswordResetStep.username,
      clearResetToken: true,
      clearFailure: true,
      resendSeconds: 0,
    );
  }

  /// Clears any visible error as soon as the user starts correcting the form.
  void clearFailure() {
    if (state.failure != null) {
      state = state.copyWith(clearFailure: true);
    }
  }

  void _fail(Object error, AuthErrorScope scope) {
    if (_disposed) return;
    final exception = error is ApiException
        ? error
        : const ApiException(kind: ApiErrorKind.unknown);
    state = state.copyWith(
      submitting: false,
      failure: PasswordResetFailure(exception, scope),
    );
  }

  void _restartFromUsername(ApiException error) {
    _stopCooldown();
    state = PasswordResetState(
      username: state.username,
      failure: PasswordResetFailure(error, AuthErrorScope.resetPassword),
    );
  }

  bool _isTooManyRequests(Object error) =>
      error is ApiException && error.kind == ApiErrorKind.tooManyRequests;

  bool _isResetTokenInvalid(Object error) =>
      error is ApiException &&
      error.kind == ApiErrorKind.badRequest &&
      error.code == AuthErrorCodes.resetTokenInvalid;

  void _startCooldown() {
    _cooldown?.cancel();
    state = state.copyWith(
      resendSeconds: PasswordResetRules.resendCooldownSeconds,
    );
    _cooldown = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = state.resendSeconds - 1;
      if (left <= 0) timer.cancel();
      state = state.copyWith(resendSeconds: left < 0 ? 0 : left);
    });
  }

  void _stopCooldown() {
    _cooldown?.cancel();
    _cooldown = null;
  }
}
