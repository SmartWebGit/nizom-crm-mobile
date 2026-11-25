import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// What a toast reports; sets its icon, color and vibration.
enum AppToastKind { success, error, warning, info }

/// The app's short messages (DESIGN.md, "AppToast"): a dark plate with a status icon that appears
/// **where the finger just was** (above it), stays about 2 s and fades by itself. A new toast
/// replaces the one on screen. Success and error vibrate ([AppHaptics]).
///
/// Show one with `context.showSuccessToast(...)` and friends, or through the old
/// `messenger.showSuccess(...)` helpers (`app_snack_bar.dart`), which forward here.
abstract final class AppToast {
  /// The host of the running app ([AppToastHost] in `MaterialApp.builder`).
  static _AppToastHostState? _host;

  /// Shows [message]. Without a host (a widget test that pumps one screen) it falls back to a
  /// plain floating snack bar of [messenger] so the text is still visible.
  static void show(
    String message, {
    AppToastKind kind = AppToastKind.info,
    ScaffoldMessengerState? messenger,
  }) {
    switch (kind) {
      case AppToastKind.success:
        AppHaptics.success();
      case AppToastKind.error:
        AppHaptics.error();
      case AppToastKind.warning || AppToastKind.info:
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

/// `context.showSuccessToast(l10n.journalSaved)` etc. Read nothing from [BuildContext] after an
/// `await` other than through these helpers: they only use it to find a fallback messenger.
extension AppToastContext on BuildContext {
  void showSuccessToast(String message) => AppToast.show(
    message,
    kind: AppToastKind.success,
    messenger: ScaffoldMessenger.maybeOf(this),
  );

  void showErrorToast(String message) => AppToast.show(
    message,
    kind: AppToastKind.error,
    messenger: ScaffoldMessenger.maybeOf(this),
  );

  void showWarningToast(String message) => AppToast.show(
    message,
    kind: AppToastKind.warning,
    messenger: ScaffoldMessenger.maybeOf(this),
  );

  void showInfoToast(String message) => AppToast.show(
    message,
    kind: AppToastKind.info,
    messenger: ScaffoldMessenger.maybeOf(this),
  );
}

/// Wraps the whole app (`MaterialApp.builder`): remembers where the last finger went down and
/// draws the current toast above that point.
class AppToastHost extends StatefulWidget {
  const AppToastHost({super.key, required this.child});

  final Widget child;

  @override
  State<AppToastHost> createState() => _AppToastHostState();
}

class _AppToastHostState extends State<AppToastHost>
    with SingleTickerProviderStateMixin {

  late final AnimationController _controller = AnimationController(vsync: this);
  Timer? _hold;
  Offset? _lastTap;
  DateTime? _lastTapAt;

  /// What is on screen now; `null` when nothing is.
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
    _controller.dispose();
    super.dispose();
  }

  void _onPointerDown(PointerDownEvent event) {
    _lastTap = event.position;
    _lastTapAt = DateTime.now();
  }

  void _show(String message, AppToastKind kind) {
    final fresh =
        _lastTapAt != null &&
        DateTime.now().difference(_lastTapAt!) < AppMotion.toastTapFresh;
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
      ..forward(from: 0);
    _hold = Timer(AppMotion.toastIn + AppMotion.toastHold, () {
      if (!mounted) return;
      _controller
        ..reverseDuration = reduced ? Duration.zero : AppMotion.toastOut
        ..reverse().whenComplete(() {
          if (mounted && _controller.isDismissed) {
            setState(() => _toast = null);
          }
        });
    });
  }

  @override
  Widget build(BuildContext context) {
    final toast = _toast;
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
                    opacity: _controller,
                    child: SlideTransition(
                      position: _controller.drive(
                        Tween(
                          begin: const Offset(0, AppMotion.toastShift / 40),
                          end: Offset.zero,
                        ).chain(CurveTween(curve: AppMotion.curve)),
                      ),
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
  final AppToastKind kind;

  /// Where the finger was; `null`: bottom of the screen, above the navigation.
  final Offset? anchor;
  final int serial;
}

/// Puts the toast centered over [anchor], a bit above it, inside the screen margins; under the
/// anchor when there is no room above; at the bottom when there is no anchor.
class _ToastLayout extends SingleChildLayoutDelegate {
  _ToastLayout({required this.anchor, required this.padding});

  final Offset? anchor;
  final EdgeInsets padding;

  /// Distance between the finger and the toast.
  static const double _gap = 56;

  /// Room left at the bottom for the navigation bar when there is no anchor.
  static const double _bottomRoom = 112;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints(
      maxWidth: constraints.maxWidth - AppSpacing.screenH * 2,
      maxHeight: constraints.maxHeight,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final minX = AppSpacing.screenH;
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

/// The plate itself: dark, radius 12, a status icon and a 14/700 white line.
class AppToastContent extends StatelessWidget {
  const AppToastContent({
    super.key,
    required this.message,
    required this.kind,
    this.plain = false,
  });

  final String message;
  final AppToastKind kind;

  /// Inside a SnackBar (fallback): no plate of its own, the snack bar already is one.
  final bool plain;

  static IconData iconOf(AppToastKind kind) => switch (kind) {
    AppToastKind.success => Icons.check_circle_rounded,
    AppToastKind.error => Icons.error_rounded,
    AppToastKind.warning => Icons.warning_rounded,
    AppToastKind.info => Icons.info_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final color = switch (kind) {
      AppToastKind.success => colors.snackSuccess,
      AppToastKind.error => colors.snackError,
      AppToastKind.warning => colors.snackWarning,
      AppToastKind.info => colors.snackInfo,
    };
    final row = Row(
      mainAxisSize: plain ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Icon(iconOf(kind), color: color, size: 20),
        const SizedBox(width: AppSpacing.s2),
        Flexible(
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onInverseSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
    if (plain) return row;
    return Material(
      color: scheme.inverseSurface,
      elevation: 8,
      shadowColor: colors.shadow,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdBorder),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.iconButtonMedium),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: AppSpacing.s2h,
          ),
          child: row,
        ),
      ),
    );
  }
}
