import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_token_manager.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/push_controller.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';

final profileAccountActionsProvider = Provider<ProfileAccountActions>(
  ProfileAccountActions.new,
);

/// What the profile sheets change on the account. The sheets call this, not the repository; after a
/// change that shows on the profile (e-mail, photo) the profile reloads here, in one place.
class ProfileAccountActions {
  ProfileAccountActions(this._ref);

  final Ref _ref;

  UserRepository get _repository => _ref.read(userRepositoryProvider);

  Future<void> changeEmail(String newEmail) async {
    await _repository.changeEmail(newEmail: newEmail);
    _ref.invalidate(userProfileProvider);
  }

  /// The answer's token pair is saved: the old refresh token no longer works. Nothing on the
  /// profile shows the password, so nothing reloads. The server forgot every phone of the person
  /// with the old sign-in: this one registers again for push.
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final tokens = await _repository.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );
    await _ref.read(authTokenManagerProvider).save(tokens);
    unawaited(_ref.read(pushControllerProvider).sync());
  }

  /// Signs out every device, this phone included: the login screen follows.
  Future<void> logoutAll() async {
    await _repository.logoutAll();
    _ref.read(selectedCenterIdProvider.notifier).select(null);
    await _ref.read(authControllerProvider.notifier).forgetSession();
  }

  Future<void> updatePhoto({
    required Uint8List bytes,
    required String fileName,
  }) async {
    await _repository.updateProfilePicture(bytes: bytes, fileName: fileName);
    _ref.invalidate(userProfileProvider);
  }
}
