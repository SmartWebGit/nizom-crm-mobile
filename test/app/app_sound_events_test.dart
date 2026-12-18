import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/app/app_sound_events.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/enums/sound_level.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';

const _session = AuthSession(
  token: 'token',
  user: AuthUser(id: '1', fullName: 'Mentor', role: Role.mentor),
);

/// The network as a test controls it.
class _Network extends Notifier<bool> {
  @override
  bool build() => true;

  // ignore: use_setters_to_change_properties, an action of the test.
  void set(bool online) => state = online;
}

final _networkProvider = NotifierProvider<_Network, bool>(_Network.new);

/// A session the test signs in and out by hand.
class _Auth extends AuthController {
  _Auth(this._initial);

  final AuthSession? _initial;

  @override
  Future<AuthSession?> build() async => _initial;

  void signInAs(AuthSession session) => state = AsyncData(session);

  void signOutNow() => state = const AsyncData(null);
}

class _Listener extends ConsumerWidget {
  const _Listener();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    listenSoundEvents(ref);
    return const SizedBox();
  }
}

void main() {
  late List<String> played;

  setUp(() {
    resetNetworkSounds();
    played = AppSounds.debugPlayed = [];
    AppSounds.level = SoundLevel.all;
  });
  tearDown(() {
    resetNetworkSounds();
    AppSounds.debugPlayed = null;
    AppSounds.level = SoundLevel.off;
  });

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    AuthSession? session,
  }) async {
    final container = ProviderContainer(
      overrides: [
        isOnlineProvider.overrideWith(
          (ref) => Stream.value(ref.watch(_networkProvider)),
        ),
        authControllerProvider.overrideWith(() => _Auth(session)),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const _Listener()),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('start-up is silent: the first network answer, a saved session', (
    tester,
  ) async {
    await pump(tester, session: _session);
    expect(played, isEmpty);
  });

  /// Longer than the settle time of the network sounds.
  const settled = Duration(seconds: 3);

  testWidgets('the network goes and comes back', (tester) async {
    final container = await pump(tester);

    container.read(_networkProvider.notifier).set(false);
    await tester.pump();
    await tester.pump(settled);
    expect(played, ['disconnect']);

    container.read(_networkProvider.notifier).set(true);
    await tester.pump();
    await tester.pump(settled);
    expect(played, ['disconnect', 'connect']);
  });

  testWidgets('a blip of the network makes no sound at all', (tester) async {
    final container = await pump(tester);
    final network = container.read(_networkProvider.notifier);

    network.set(false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    network.set(true);
    await tester.pump();
    await tester.pump(settled);

    expect(played, isEmpty);
  });

  testWidgets('a flap after the network was lost is told once each way', (
    tester,
  ) async {
    final container = await pump(tester);
    final network = container.read(_networkProvider.notifier);

    network.set(false);
    await tester.pump();
    await tester.pump(settled);
    // Back and gone again within a second: still "lost", nothing new to say.
    network.set(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    network.set(false);
    await tester.pump();
    await tester.pump(settled);
    expect(played, ['disconnect']);

    network.set(true);
    await tester.pump();
    await tester.pump(settled);
    expect(played, ['disconnect', 'connect']);
  });

  testWidgets('signing in unlocks, signing out locks', (tester) async {
    final container = await pump(tester);
    final auth = container.read(authControllerProvider.notifier) as _Auth;

    auth.signInAs(_session);
    await tester.pump();
    auth.signOutNow();
    await tester.pump();

    expect(played, ['unlock', 'lock']);
  });
}
