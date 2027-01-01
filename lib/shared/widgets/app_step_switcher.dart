import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Moves between the steps of a flow (`ForgotPasswordScreen`, `ParentLoginScreen`): forward steps
/// glide in from the right while the old step leaves left; going back reverses direction. Adapts
/// height smoothly so the surrounding card never jumps.
///
/// [child] must carry a key that differs per step. Pass [stepIndex] to enable directional back
/// motion (defaults to forward when omitted).
class AppStepSwitcher extends StatefulWidget {
  const AppStepSwitcher({super.key, required this.child, this.stepIndex});

  final Widget child;

  /// Numeric step order (`0, 1, 2...`): increasing slides forward, decreasing slides back.
  final int? stepIndex;

  @override
  State<AppStepSwitcher> createState() => _AppStepSwitcherState();
}

class _AppStepSwitcherState extends State<AppStepSwitcher> {
  int _direction = 1;
  final Map<Key?, int> _exits = {};
  static const int _exitsKept = 4;

  @override
  void didUpdateWidget(AppStepSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.child.key == oldWidget.child.key) return;
    final prev = oldWidget.stepIndex;
    final next = widget.stepIndex;
    _direction = (prev != null && next != null && next < prev) ? -1 : 1;
    _exits.remove(widget.child.key);
    _exits[oldWidget.child.key] = -_direction;
    while (_exits.length > _exitsKept) {
      _exits.remove(_exits.keys.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    final rtl = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    final currentKey = widget.child.key;

    return ClipRect(
      child: AnimatedSize(
        duration: reduced ? Duration.zero : AppMotion.base,
        curve: AppMotion.standard,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: reduced ? Duration.zero : AppMotion.base,
          reverseDuration: reduced ? Duration.zero : AppMotion.fast,
          switchInCurve: AppMotion.enter,
          switchOutCurve: AppMotion.exitReverse,
          layoutBuilder: (currentChild, previousChildren) => Stack(
            alignment: Alignment.topCenter,
            children: [...previousChildren, ?currentChild],
          ),
          transitionBuilder: (child, animation) {
            final isIncoming = child.key == currentKey;
            final sign =
                (isIncoming ? _direction : (_exits[child.key] ?? -_direction)) *
                rtl;
            final offset = reduced
                ? Offset.zero
                : Offset(sign * AppMotion.stepShift, 0);
            return ExcludeSemantics(
              excluding: !isIncoming,
              child: IgnorePointer(
                ignoring: !isIncoming,
                child: FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: offset,
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
              ),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}
