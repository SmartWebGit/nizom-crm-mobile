import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/network/network_gate_provider.dart';

/// Intercepts the Android system back gesture/button before [MaterialApp] / `Router` while the app
/// is blocked by [OfflineGate], so neither open sheets nor underlying routes can pop.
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
  Future<bool> didPopRoute() async {
    return ref.read(networkGateProvider).isBlocked;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
