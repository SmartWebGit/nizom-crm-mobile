import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Swaps one view of a picker for another (the calendar's days, months and years): the old view
/// fades out, the new one fades in growing from [AppMotion.popFrom], like a window that opens.
/// [state] names the view; rebuilds with the same name pass straight through.
///
/// Every view gets the whole size of the parent.
class AppZoomSwitcher extends StatelessWidget {
  const AppZoomSwitcher({super.key, required this.state, required this.child});

  final Object state;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.resolve(context, AppMotion.base),
      switchInCurve: AppMotion.curve,
      switchOutCurve: AppMotion.exitCurve,
      layoutBuilder: (current, previous) =>
          Stack(fit: StackFit.expand, children: [...previous, ?current]),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(
            begin: AppMotion.popFrom,
            end: 1,
          ).animate(animation),
          child: child,
        ),
      ),
      child: KeyedSubtree(key: ValueKey(state), child: child),
    );
  }
}
