import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/app/app_sound_events.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/network/network_gate_provider.dart';
import 'package:nizom_crm_mobile/core/network/network_probe.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';

import '../support/record_sounds.dart';

class _Network extends Notifier<bool> {
  @override
  bool build() => true;

  // ignore: use_setters_to_change_properties, an action of the test.
  void set(bool online) => state = online;
}

final _networkProvider = NotifierProvider<_Network, bool>(_Network.new);

class _NoSession extends AuthController {
  @override
  Future<AuthSession?> build() async => null;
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
  setUp(resetNetworkSounds);
  tearDown(resetNetworkSounds);

  testWidgets('"online" stays silent while the modal still blocks the app', (
    tester,
  ) async {
    final played = recordSounds();
    final container = ProviderContainer(
      overrides: [
        isOnlineProvider.overrideWith(
          (ref) => Stream.value(ref.watch(_networkProvider)),
        ),
        // Wi-Fi is back, the internet is not.
        networkProbeProvider.overrideWithValue(() async => false),
        authControllerProvider.overrideWith(_NoSession.new),
      ],
    );
    addTearDown(container.dispose);
    container.listen(networkGateProvider, (_, _) {}, fireImmediately: true);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const _Listener()),
    );
    await tester.pumpAndSettle();

    container.read(_networkProvider.notifier).set(false);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(played, [AppSound.offline]);
    expect(container.read(networkGateProvider).isBlocked, isTrue);

    container.read(_networkProvider.notifier).set(true);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(container.read(networkGateProvider).isBlocked, isTrue);
    expect(played, [AppSound.offline]);
  });
}
