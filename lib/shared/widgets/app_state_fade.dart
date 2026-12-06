import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Cross-fades between the states of a block (loading skeleton, content, empty, error) so the
/// content does not pop in. [state] names the current state: a new name fades, while rebuilds with
/// the same name (fresh data, a refresh) pass straight through.
///
/// Each child keeps the constraints of the parent, as if there were no fade around it.
class AppStateFade extends StatelessWidget {
  const AppStateFade({super.key, required this.state, required this.child});

  final Object state;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.resolve(context, AppMotion.base),
      switchInCurve: AppMotion.curve,
      switchOutCurve: AppMotion.exitCurve,
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.passthrough,
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      child: KeyedSubtree(key: ValueKey(state), child: child),
    );
  }
}
