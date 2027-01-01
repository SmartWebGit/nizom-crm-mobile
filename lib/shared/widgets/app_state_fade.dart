import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Cross-fades between the states of a block (loading skeleton, content, empty, error) so the
/// content does not pop in. [state] names the current state: a new name fades, while rebuilds with
/// the same name (fresh data, a refresh) pass straight through.
///
/// With [animateIncoming] `false`, the outgoing state (e.g. a skeleton) still fades out cleanly
/// while the incoming child handles its own row entrance cascade without double-fading.
class AppStateFade extends StatelessWidget {
  const AppStateFade({
    super.key,
    required this.state,
    required this.child,
    this.animateIncoming = true,
    this.alignment = Alignment.topCenter,
  });

  final Object state;
  final Widget child;
  final bool animateIncoming;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final currentKey = ValueKey(state);
    return AnimatedSwitcher(
      duration: AppMotion.resolve(context, AppMotion.base),
      reverseDuration: AppMotion.resolve(context, AppMotion.fast),
      switchInCurve: AppMotion.enter,
      switchOutCurve: AppMotion.exitReverse,
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.passthrough,
        alignment: alignment,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) {
        final isCurrent = child.key == currentKey;
        return ExcludeSemantics(
          excluding: !isCurrent,
          child: IgnorePointer(
            ignoring: !isCurrent,
            child: FadeTransition(
              opacity: !animateIncoming && isCurrent
                  ? kAlwaysCompleteAnimation
                  : animation,
              child: child,
            ),
          ),
        );
      },
      child: KeyedSubtree(key: currentKey, child: child),
    );
  }
}
