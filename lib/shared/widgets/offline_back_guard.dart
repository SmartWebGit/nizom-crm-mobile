import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/network/network_gate_provider.dart';

/// Intercepts the Android system back gesture/button before [MaterialApp] / `Router` while the app
/// is blocked by [OfflineGate], so neither open sheets nor underlying routes can pop. It also
/// re-checks the connection when the app comes back to the foreground while blocked, on every
/// screen (sign-in, language, splash included, not only inside the signed-in shell).
///
/// Wrap [MaterialApp] / [MaterialApp.router] with this widget so its [WidgetsBindingObserver] is
/// registered ahead of `WidgetsApp`.
class OfflineBackGuard extends ConsumerStatefulWidget {
  const OfflineBackGuard({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<OfflineBackGuard> createState() => _OfflineBackGuardState();
}

class _OfflineBackGuardState extends ConsumerState<OfflineBackGuard>
    with WidgetsBindingObserver {
  bool get _blocked => ref.read(networkGateProvider).isBlocked;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async => _blocked;

  /// Android 14+ predictive back: claiming the gesture stops the route preview and the pop.
  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) => _blocked;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _blocked) {
      unawaited(ref.read(networkGateProvider.notifier).retryNow());
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
