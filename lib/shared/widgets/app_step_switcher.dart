import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Moves between the steps of one flow: the old step fades out, the new one fades in and slides a
/// little from the side. [child] must carry a key that differs from step to step, otherwise
/// nothing is switched.
class AppStepSwitcher extends StatelessWidget {
  const AppStepSwitcher({super.key, required this.child});

  final Widget child;

  /// How far (share of the width) the entering step travels.
  static const double _shift = 0.04;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.resolve(context, AppMotion.slow),
      switchInCurve: AppMotion.curve,
      switchOutCurve: AppMotion.exitCurve,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: Alignment.topCenter,
          children: [...previousChildren, ?currentChild],
        );
      },
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(_shift, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
