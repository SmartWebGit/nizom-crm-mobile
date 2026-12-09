import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/features/auth/data/password_reset_repository.dart';
import 'package:nizom_crm_mobile/features/auth/domain/auth_error_codes.dart';
import 'package:nizom_crm_mobile/features/auth/domain/password_reset_rules.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_error_message.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/providers/password_reset_controller.dart';

import 'support/fake_password_reset_repository.dart';

const _tooOften = ApiException(
  kind: ApiErrorKind.tooManyRequests,
  statusCode: 429,
);
const _badRequest = ApiException(
  kind: ApiErrorKind.badRequest,
  statusCode: 400,
);
const _tooMany = ApiException(
  kind: ApiErrorKind.tooManyRequests,
  statusCode: 429,
);
const _tokenInvalid = ApiException(
  kind: ApiErrorKind.badRequest,
  statusCode: 400,
  code: AuthErrorCodes.resetTokenInvalid,
);

void main() {
  late FakePasswordResetRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = FakePasswordResetRepository();
    container = ProviderContainer(
      overrides: [passwordResetRepositoryProvider.overrideWithValue(repo)],
    );
    // An auto-dispose provider forgets its state when nobody listens; this keeps it alive.
    container.listen(passwordResetControllerProvider, (_, _) {});
    addTearDown(container.dispose);
  });

  PasswordResetState state() => container.read(passwordResetControllerProvider);
  PasswordResetController controller() =>
      container.read(passwordResetControllerProvider.notifier);

  Future<void> reachCodeStep() async {
    await controller().sendCode('ivan');
  }

  Future<void> reachPasswordStep() async {
    await reachCodeStep();
    await controller().verifyCode('123456');
  }

  test('starts on the first step with nothing in it', () {
    expect(state().step, PasswordResetStep.username);
    expect(state().username, isEmpty);
    expect(state().resetToken, isNull);
    expect(state().failure, isNull);
    expect(state().resendSeconds, 0);
  });

  group('sendCode', () {
    test(
      'trims the login, moves to the code step and starts the countdown',
      () async {
        final ok = await controller().sendCode('  ivan  ');

        expect(ok, isTrue);
        expect(repo.calls, ['send:ivan']);
        expect(state().step, PasswordResetStep.code);
        expect(state().username, 'ivan');
        expect(state().submitting, isFalse);
        expect(state().resendSeconds, PasswordResetRules.resendCooldownSeconds);
      },
    );

    test('stays on the first step when sending is refused', () async {
      repo.sendError = _tooOften;

      final ok = await controller().sendCode('nobody');

      expect(ok, isFalse);
      expect(state().step, PasswordResetStep.username);
      expect(state().submitting, isFalse);
      expect(state().failure?.scope, AuthErrorScope.sendCode);
      expect(state().failure?.error.kind, ApiErrorKind.tooManyRequests);
      expect(state().resendSeconds, 0);
    });

    test('an unexpected error becomes an unknown ApiException', () async {
      repo.sendError = StateError('boom');

      await controller().sendCode('ivan');

      expect(state().failure?.error.kind, ApiErrorKind.unknown);
    });

    test('a new attempt clears the old error', () async {
      repo.sendError = _tooOften;
      await controller().sendCode('nobody');
      repo.sendError = null;

      await controller().sendCode('ivan');

      expect(state().failure, isNull);
    });
  });

  group('resendCode', () {
    test('is refused during the countdown', () async {
      await reachCodeStep();

      final ok = await controller().resendCode();

      expect(ok, isFalse);
      expect(repo.calls, ['send:ivan']);
    });

    test('is refused outside the code step', () async {
      expect(await controller().resendCode(), isFalse);
      expect(repo.calls, isEmpty);
    });
  });

  group('verifyCode', () {
    test('keeps the reset token and moves to the password step', () async {
      await reachCodeStep();

      final ok = await controller().verifyCode(' 123456 ');

      expect(ok, isTrue);
      expect(repo.calls.last, 'verify:ivan:123456');
      expect(state().step, PasswordResetStep.newPassword);
      expect(state().resetToken, 'token-1');
      expect(state().resendSeconds, 0);
      expect(state().failure, isNull);
    });

    test('a wrong code stays on the step with an error', () async {
      await reachCodeStep();
      repo.verifyError = _badRequest;

      final ok = await controller().verifyCode('000000');

      expect(ok, isFalse);
      expect(state().step, PasswordResetStep.code);
      expect(state().resetToken, isNull);
      expect(state().failure?.scope, AuthErrorScope.verifyCode);
      expect(state().resendSeconds, PasswordResetRules.resendCooldownSeconds);
    });

    test('too many tries lets the person ask for a new code at once', () async {
      await reachCodeStep();
      repo.verifyError = _tooMany;

      await controller().verifyCode('000000');

      expect(state().step, PasswordResetStep.code);
      expect(state().failure?.error.kind, ApiErrorKind.tooManyRequests);
      expect(state().resendSeconds, 0);
    });

    test('does nothing before the code step', () async {
      expect(await controller().verifyCode('123456'), isFalse);
      expect(repo.calls, isEmpty);
    });
  });

  group('resetPassword', () {
    test('succeeds once and forgets the token', () async {
      await reachPasswordStep();

      final ok = await controller().resetPassword(
        newPassword: 'secret1',
        confirmPassword: 'secret1',
      );

      expect(ok, isTrue);
      expect(repo.calls.last, 'reset:token-1:secret1:secret1');
      expect(state().resetToken, isNull);

      // The token is spent: a second tap sends nothing.
      final again = await controller().resetPassword(
        newPassword: 'secret1',
        confirmPassword: 'secret1',
      );
      expect(again, isFalse);
      expect(repo.calls.where((c) => c.startsWith('reset:')), hasLength(1));
    });

    test(
      'RESET_TOKEN_INVALID sends the person back to the first step',
      () async {
        await reachPasswordStep();
        repo.resetError = _tokenInvalid;

        final ok = await controller().resetPassword(
          newPassword: 'secret1',
          confirmPassword: 'secret1',
        );

        expect(ok, isFalse);
        expect(state().step, PasswordResetStep.username);
        expect(state().resetToken, isNull);
        expect(state().username, 'ivan');
        expect(state().failure?.scope, AuthErrorScope.resetPassword);
        expect(state().failure?.error.code, AuthErrorCodes.resetTokenInvalid);
        expect(state().submitting, isFalse);
      },
    );

    test('another 400 stays on the password step', () async {
      await reachPasswordStep();
      repo.resetError = _badRequest;

      final ok = await controller().resetPassword(
        newPassword: 'secret1',
        confirmPassword: 'secret1',
      );

      expect(ok, isFalse);
      expect(state().step, PasswordResetStep.newPassword);
      expect(state().resetToken, 'token-1');
      expect(state().failure?.scope, AuthErrorScope.resetPassword);
    });

    test('does nothing before the password step', () async {
      await reachCodeStep();

      final ok = await controller().resetPassword(
        newPassword: 'secret1',
        confirmPassword: 'secret1',
      );

      expect(ok, isFalse);
      expect(repo.calls, ['send:ivan']);
    });
  });

  group('back', () {
    test('from the code step lands on the first, keeping the login', () async {
      await reachCodeStep();

      controller().back();

      expect(state().step, PasswordResetStep.username);
      expect(state().username, 'ivan');
      expect(state().resendSeconds, 0);
    });

    test(
      'from the password step drops the token and lands on the first',
      () async {
        await reachPasswordStep();

        controller().back();

        expect(state().step, PasswordResetStep.username);
        expect(state().resetToken, isNull);
      },
    );

    test('on the first step it changes nothing', () {
      controller().back();

      expect(state().step, PasswordResetStep.username);
    });
  });
}
