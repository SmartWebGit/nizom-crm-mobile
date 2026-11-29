import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/profile_account_actions.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';

class _Repo extends UserRepository {
  _Repo() : super(Dio());

  int meCalls = 0;
  final calls = <String>[];

  @override
  Future<UserProfile> me() async {
    meCalls++;
    return const UserProfile(id: 1, fullName: 'Test', role: Role.mentor);
  }

  @override
  Future<void> changeEmail({required String newEmail}) async =>
      calls.add('email $newEmail');

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async => calls.add('password');

  @override
  Future<void> updateProfilePicture({
    required Uint8List bytes,
    required String fileName,
  }) async => calls.add('photo $fileName ${bytes.length}');
}

void main() {
  late _Repo repo;
  late ProviderContainer container;

  setUp(() async {
    repo = _Repo();
    container = ProviderContainer(
      overrides: [userRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    // The profile is on screen: someone listens to it.
    container.listen(userProfileProvider, (_, _) {});
    await container.read(userProfileProvider.future);
  });

  ProfileAccountActions actions() =>
      container.read(profileAccountActionsProvider);

  test('a new e-mail is sent and the profile reloads', () async {
    await actions().changeEmail('new@mail.tj');
    await container.read(userProfileProvider.future);
    expect(repo.calls, ['email new@mail.tj']);
    expect(repo.meCalls, 2);
  });

  test('a new photo is sent with its name and the profile reloads', () async {
    await actions().updatePhoto(
      bytes: Uint8List.fromList([1, 2, 3]),
      fileName: 'me.jpg',
    );
    await container.read(userProfileProvider.future);
    expect(repo.calls, ['photo me.jpg 3']);
    expect(repo.meCalls, 2);
  });

  test('a new password does not reload the profile', () async {
    await actions().changePassword(
      oldPassword: 'old12345',
      newPassword: 'new12345',
      confirmPassword: 'new12345',
    );
    await container.read(userProfileProvider.future);
    expect(repo.calls, ['password']);
    expect(repo.meCalls, 1);
  });
}
