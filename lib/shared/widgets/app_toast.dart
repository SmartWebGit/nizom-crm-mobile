import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast_content.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// Short status messages above the last tap (DESIGN.md, "AppToast"): stay ~2 s, fade out faster
/// than they entered, and replace smoothly in place without jumping back to zero.
abstract final class AppToast {
  static _AppToastHostState? _host;

  /// Shows [message]; falls back to [messenger]'s SnackBar in isolated widget tests without a host.
  static void show(
    String message, {
    AppTone kind = AppTone.info,
    ToastEvent event = ToastEvent.saved,
    ScaffoldMessengerState? messenger,
  }) {
    switch (kind) {
      case AppTone.success:
        AppHaptics.success();
        final sound = event.sound;
        if (sound != null) AppSounds.play(sound);
      case AppTone.error:
        AppHaptics.error();
        AppSounds.play(AppSound.error);
      case AppTone.warning:
        AppSounds.play(AppSound.warning);
      case AppTone.info || AppTone.neutral:
        break;
    }
    final host = _host;
    if (host != null && host.mounted) {
      host._show(message, kind);
      return;
    }
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: AppToastContent(message: message, kind: kind, plain: true),
        ),
      );
  }
}

/// The one way to show a toast. Read `ScaffoldMessenger.of(context)` before an `await`.
extension AppToastMessenger on ScaffoldMessengerState {
  /// [event]: when the news is not "saved" (deleted, a payment), so that it sounds like what it is.
  void showSuccess(String message, {ToastEvent event = ToastEvent.saved}) =>
      AppToast.show(
        message,
        kind: AppTone.success,
        event: event,
        messenger: this,
      );

  void showError(String message) =>
      AppToast.show(message, kind: AppTone.error, messenger: this);

  void showWarning(String message) =>
      AppToast.show(message, kind: AppTone.warning, messenger: this);

  void showInfo(String message) => AppToast.show(message, messenger: this);
}

/// Wraps the whole app (`MaterialApp.builder`): tracks the last tap and draws the active toast.
class AppToastHost extends StatefulWidget {
  const AppToastHost({super.key, required this.child});

  final Widget child;

  @override
  State<AppToastHost> createState() => _AppToastHostState();
}

class _AppToastHostState extends State<AppToastHost>
    with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late final CurvedAnimation _curved = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.enter,
    reverseCurve: AppMotion.exitReverse,
  );
  late final AnimationController _pulse = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late final Listenable _motion = Listenable.merge([_curved, _pulse]);

  Timer? _hold;
  Offset? _lastTap;
  DateTime? _lastTapAt;
  _Toast? _toast;

  @override
  void initState() {
    super.initState();
    AppToast._host = this;
  }

  @override
  void dispose() {
    if (AppToast._host == this) AppToast._host = null;
    _hold?.cancel();
    _curved.dispose();
    _controller.dispose();
    _pulse.dispose();
    super.dispose();
  }

  void _onPointerDown(PointerDownEvent event) {
    _lastTap = event.position;
    _lastTapAt = DateTime.now(); // design-ok: таймер двойного нажатия, не дата
  }

  void _show(String message, AppTone kind) {
    final now = DateTime.now(); // design-ok: таймер двойного нажатия, не дата
    final fresh =
        _lastTapAt != null &&
        now.difference(_lastTapAt!) < AppMotion.toastTapFresh;
    final replacing = _toast != null && _controller.value > 0.25;
    _hold?.cancel();
    setState(() {
      _toast = _Toast(
        message: message,
        kind: kind,
        anchor: fresh ? _lastTap : null,
        serial: (_toast?.serial ?? 0) + 1,
      );
    });

    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _controller
      ..duration = reduced ? Duration.zero : AppMotion.toastIn
      ..reverseDuration = reduced ? Duration.zero : AppMotion.toastOut;
    if (reduced) {
      _controller.value = 1;
      _pulse.value = 1;
    } else if (replacing) {
      // Interruptible replace: stay visible, gently spring-pulse as the new message takes over.
      if (_controller.value < 1) _controller.forward();
      _pulse.animateWith(
        AppMotion.spring(AppMotion.controlSpring, from: 0.95, to: 1.0),
      );
    } else {
      _pulse.value = 1;
      _controller.forward(from: 0);
    }

    final wait = replacing
        ? AppMotion.toastHold
        : AppMotion.toastIn + AppMotion.toastHold;
    _hold = Timer(wait, () {
      if (!mounted) return;
      _controller.reverse().whenComplete(() {
        if (mounted && _controller.isDismissed) {
          setState(() => _toast = null);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final toast = _toast;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onPointerDown,
      child: Stack(
        children: [
          widget.child,
          if (toast != null)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomSingleChildLayout(
                  delegate: _ToastLayout(
                    anchor: toast.anchor,
                    padding: MediaQuery.paddingOf(context),
                  ),
                  child: FadeTransition(
                    opacity: _curved,
                    child: AnimatedBuilder(
                      animation: _motion,
                      builder: (context, child) {
                        final dy = reduced
                            ? 0.0
                            : AppMotion.toastShift * (1 - _curved.value);
                        final scale = reduced ? 1.0 : _pulse.value;
                        return Transform.translate(
                          offset: Offset(0, dy),
                          child: Transform.scale(scale: scale, child: child),
                        );
                      },
                      child: RepaintBoundary(
                        child: Semantics(
                          liveRegion: true,
                          child: AppToastContent(
                            key: ValueKey(toast.serial),
                            message: toast.message,
                            kind: toast.kind,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

@immutable
class _Toast {
  const _Toast({
    required this.message,
    required this.kind,
    required this.anchor,
    required this.serial,
  });

  final String message;
  final AppTone kind;
  final Offset? anchor;
  final int serial;
}

class _ToastLayout extends SingleChildLayoutDelegate {
  _ToastLayout({required this.anchor, required this.padding});

  final Offset? anchor;
  final EdgeInsets padding;

  static const double _gap = 56;
  static const double _bottomRoom = 112;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: constraints.maxWidth - AppSpacing.screenH * 2,
        maxHeight: constraints.maxHeight,
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    const minX = AppSpacing.screenH;
    final maxX = size.width - AppSpacing.screenH - childSize.width;
    final minY = padding.top + AppSpacing.s2;
    final maxY =
        size.height - padding.bottom - childSize.height - AppSpacing.s2;
    final point = anchor;
    if (point == null) {
      return Offset(
        (size.width - childSize.width) / 2,
        (size.height - padding.bottom - _bottomRoom - childSize.height).clamp(
          minY,
          maxY,
        ),
      );
    }
    final x = (point.dx - childSize.width / 2).clamp(minX, maxX);
    final above = point.dy - _gap - childSize.height;
    final y = above >= minY ? above : point.dy + _gap / 2;
    return Offset(x, y.clamp(minY, maxY));
  }

  @override
  bool shouldRelayout(_ToastLayout oldDelegate) =>
      oldDelegate.anchor != anchor || oldDelegate.padding != padding;
}
