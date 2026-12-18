import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Lets a block appear and go away without the screen jumping: the space it takes grows and
/// shrinks while the block fades in or out. Pass `null` while there is nothing to show (an error
/// line, a hint, the offline banner). Another block of the same type just replaces the text.
class AppReveal extends StatelessWidget {
  const AppReveal({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.resolve(context, AppMotion.base);
    return AnimatedSize(
      duration: duration,
      curve: AppMotion.curve,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: AppMotion.curve,
        switchOutCurve: AppMotion.exitCurve,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          children: [...previous, ?current],
        ),
        child: child ?? const SizedBox(width: double.infinity),
      ),
    );
  }
}
