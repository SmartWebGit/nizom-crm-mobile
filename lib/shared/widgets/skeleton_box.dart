import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_group.dart';

/// A pulsing grey block shown while data loads. Inside a [SkeletonGroup] it shares the parent
/// controller instead of creating its own animation controller.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height = 16,
    this.radius = AppRadius.md,
  });

  /// `null`: as wide as the parent allows (nothing where the width is unlimited, as in a `Row`).
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: context.appColors.skeleton,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: SizedBox(
        width: width,
        height: height,
        // Without it a block in a centred `Column` is 0 wide, so the loading state is blank.
        child: width == null
            ? const LimitedBox(maxWidth: 0, child: SizedBox.expand())
            : null,
      ),
    );

    if (SkeletonGroup.contains(context)) {
      return box;
    }
    return _StandalonePulse(child: box);
  }
}

class _StandalonePulse extends StatefulWidget {
  const _StandalonePulse({required this.child});

  final Widget child;

  @override
  State<_StandalonePulse> createState() => _StandalonePulseState();
}

class _StandalonePulseState extends State<_StandalonePulse>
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
