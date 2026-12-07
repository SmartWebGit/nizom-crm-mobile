import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_tokens.dart';
import 'package:nizom_crm_mobile/core/auth/token_storage.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/push_controller.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/profile_account_actions.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';

import '../../support/fake_token_storage.dart';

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
  Future<AuthTokens> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    calls.add('password');
    return tokenPair('new');
  }

  @override
  Future<void> logoutAll() async => calls.add('logout-all');

  @override
  Future<void> updateProfilePicture({
    required Uint8List bytes,
    required String fileName,
  }) async => calls.add('photo $fileName ${bytes.length}');
}

/// Counts the push registrations; the real one needs Firebase and a signed-in app.
class _Push implements PushController {
  var syncs = 0;

  @override
  Future<void> sync() async => syncs++;

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Repo repo;
  late FakeTokenStorage tokens;
  late ProviderContainer container;
  late _Push push;

  setUp(() async {
    repo = _Repo();
    tokens = FakeTokenStorage(tokenPair('old'));
    push = _Push();
    container = ProviderContainer(
      overrides: [
        userRepositoryProvider.overrideWithValue(repo),
        tokenStorageProvider.overrideWithValue(tokens),
        pushControllerProvider.overrideWithValue(push),
      ],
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

  test('a new password keeps the new token pair and does not reload the '
      'profile', () async {
    await actions().changePassword(
      oldPassword: 'old12345',
      newPassword: 'new12345',
      confirmPassword: 'new12345',
    );
    await container.read(userProfileProvider.future);
    expect(repo.calls, ['password']);
    expect(repo.meCalls, 1);
    expect(tokens.tokens?.refreshToken, 'refresh-new');
    // The server forgot this phone with the old sign-in: it registers again.
    expect(push.syncs, 1);
  });

  test('sign out on all devices ends the session here too', () async {
    await container.read(authControllerProvider.future);
    await tokens.write(tokenPair('signed-in'));
    await actions().logoutAll();
    expect(repo.calls, ['logout-all']);
    expect(tokens.tokens, isNull);
    expect(container.read(authControllerProvider).value, isNull);
  });
}
