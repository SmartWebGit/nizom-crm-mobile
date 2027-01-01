import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Lets a block appear and go away without the screen jumping: the space it takes grows and
/// shrinks smoothly while the block fades in or out. Pass `null` while there is nothing to show
/// (an error line, a hint, the offline banner, the journal save bar).
class AppReveal extends StatelessWidget {
  const AppReveal({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final enter = AppMotion.resolve(context, AppMotion.base);
    final exit = AppMotion.resolve(context, AppMotion.fast);
    final currentKey = ValueKey<Object?>(child?.key ?? (child != null));
    return AnimatedSize(
      duration: enter,
      reverseDuration: exit,
      curve: AppMotion.enter,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: enter,
        reverseDuration: exit,
        switchInCurve: AppMotion.enter,
        switchOutCurve: AppMotion.exitReverse,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          children: [...previous, ?current],
        ),
        transitionBuilder: (child, animation) {
          final isCurrent = child.key == currentKey;
          return ExcludeSemantics(
            excluding: !isCurrent,
            child: IgnorePointer(
              ignoring: !isCurrent,
              child: FadeTransition(opacity: animation, child: child),
            ),
          );
        },
        child: KeyedSubtree(
          key: currentKey,
          child: child ?? const SizedBox(width: double.infinity),
        ),
      ),
    );
  }
}
