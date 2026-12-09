import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';

/// The sounds of the app's own events, not of a widget (DESIGN.md, "Движение, вибро и звук"): the
/// network goes and comes back, the person signs in and out. Only a change is heard: the first
/// answer at start-up (the network, a saved session) is silent. Call it from the app's `build`.
void listenSoundEvents(WidgetRef ref) {
  ref
    ..listen<AsyncValue<bool>>(isOnlineProvider, _onNetwork)
    ..listen<AsyncValue<AuthSession?>>(authControllerProvider, _onSession);
}

void _onNetwork(AsyncValue<bool>? previous, AsyncValue<bool> next) {
  final was = previous?.value;
  final now = next.value;
  if (was == null || now == null || was == now) return;
  now ? AppSounds.connect() : AppSounds.disconnect();
}

void _onSession(
  AsyncValue<AuthSession?>? previous,
  AsyncValue<AuthSession?> next,
) {
  // Start-up reads the saved tokens: not an event of the person.
  if (previous == null || previous.isLoading || next.isLoading) return;
  final wasIn = previous.value != null;
  final isIn = next.value != null;
  if (wasIn == isIn) return;
  isIn ? AppSounds.unlock() : AppSounds.lock();
}
