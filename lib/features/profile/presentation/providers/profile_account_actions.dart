import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  /// Nothing on the profile shows the password, so nothing reloads.
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) => _repository.changePassword(
    oldPassword: oldPassword,
    newPassword: newPassword,
    confirmPassword: confirmPassword,
  );

  Future<void> updatePhoto({
    required Uint8List bytes,
    required String fileName,
  }) async {
    await _repository.updateProfilePicture(bytes: bytes, fileName: fileName);
    _ref.invalidate(userProfileProvider);
  }
}
