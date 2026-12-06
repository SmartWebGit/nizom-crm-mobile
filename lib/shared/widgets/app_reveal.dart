import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Lets a block appear and go away without the screen jumping: the space it takes grows and
/// shrinks. Pass `null` while there is nothing to show (an error line, a hint).
class AppReveal extends StatelessWidget {
  const AppReveal({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AppMotion.resolve(context, AppMotion.base),
      curve: AppMotion.curve,
      child: child ?? const SizedBox.shrink(),
    );
  }
}
