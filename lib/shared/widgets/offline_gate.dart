import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/network/network_gate_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_shake.dart';
import 'package:nizom_crm_mobile/shared/widgets/offline_blocking_dialog.dart';

/// Global overlay mounted in [MaterialApp.builder] that blocks all interaction with the app while
/// there is no internet connection, preserving open sheets, typed text and scroll positions beneath.
class OfflineGate extends ConsumerStatefulWidget {
  const OfflineGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<OfflineGate> createState() => _OfflineGateState();
}

class _OfflineGateState extends ConsumerState<OfflineGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(
        vsync: this,
        duration: AppMotion.pop,
        reverseDuration: AppMotion.popExit,
      )..addStatusListener((_) {
        if (mounted) setState(() {});
      });

  late final CurvedAnimation _fade = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.enter,
    reverseCurve: AppMotion.exitReverse,
  );

  late final CurvedAnimation _scaleCurve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.popCurve,
    reverseCurve: AppMotion.exitReverse,
  );

  late final Animation<double> _scale = Tween<double>(
    begin: AppMotion.popFrom,
    end: 1.0,
  ).animate(_scaleCurve);

  final _shakeKey = GlobalKey<AppShakeState>();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      if (ref.read(networkGateProvider).isBlocked) {
        _controller.value = 1.0;
        _dismissKeyboard();
      }
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    _scaleCurve.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _dismissKeyboard() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FocusManager.instance.primaryFocus?.unfocus();
    });
  }

  void _syncAnimation(bool blocked) {
    final reduced = AppMotion.reduced(context);
    if (blocked) {
      _dismissKeyboard();
      if (reduced) {
        _controller.value = 1.0;
      } else {
        unawaited(_controller.forward());
      }
    } else {
      if (reduced) {
        _controller.value = 0.0;
      } else {
        unawaited(_controller.reverse());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<NetworkGateState>(networkGateProvider, (previous, next) {
      final wasBlocked = previous?.isBlocked ?? false;
      if (wasBlocked != next.isBlocked) {
        _syncAnimation(next.isBlocked);
      }
      final prevTick = previous?.checkFailedTick ?? 0;
      if (next.checkFailedTick > prevTick) {
        _shakeKey.currentState?.shake();
        // The buzz stays when animations are off (DESIGN.md): only the shake is skipped.
        refusedFormFeedback();
      }
    });

    final state = ref.watch(networkGateProvider);
    final showOverlay = state.isBlocked || !_controller.isDismissed;

    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          ignoring: state.isBlocked,
          child: ExcludeSemantics(
            excluding: state.isBlocked,
            // Keeps the hardware keyboard (Tab / Enter) from reaching the screen underneath.
            child: ExcludeFocus(
              excluding: state.isBlocked,
              child: widget.child,
            ),
          ),
        ),
        if (showOverlay)
          // While the card fades out the retry button must not be tappable any more.
          IgnorePointer(
            ignoring: !state.isBlocked,
            child: ExcludeSemantics(
              excluding: !state.isBlocked,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  FadeTransition(
                    opacity: _fade,
                    child: ModalBarrier(
                      dismissible: false,
                      color: Theme.of(context).colorScheme.scrim,
                    ),
                  ),
                  Center(
                    child: FadeTransition(
                      opacity: _fade,
                      child: ScaleTransition(
                        scale: _scale,
                        child: AppShake(
                          key: _shakeKey,
                          child: OfflineBlockingDialog(
                            isChecking: state.isChecking,
                            onRetry: () => unawaited(
                              ref.read(networkGateProvider.notifier).retryNow(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
