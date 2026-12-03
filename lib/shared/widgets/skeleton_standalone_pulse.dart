import 'package:material_ui/material_ui.dart';

/// The pulse of a [SkeletonBox] that stands outside a [SkeletonGroup]: it breathes on its own.
class SkeletonStandalonePulse extends StatefulWidget {
  const SkeletonStandalonePulse({super.key, required this.child});

  final Widget child;

  @override
  State<SkeletonStandalonePulse> createState() => _StandalonePulseState();
}

class _StandalonePulseState extends State<SkeletonStandalonePulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(
      milliseconds: 1000,
    ), // design-ok: пульс скелетона, исключение по длительности
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return FadeTransition(
      opacity: Tween<double>(begin: 0.5, end: 1).animate(_controller),
      child: widget.child,
    );
  }
}
