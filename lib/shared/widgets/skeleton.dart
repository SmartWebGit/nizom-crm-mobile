import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

class _SkeletonGroupScope extends InheritedWidget {
  const _SkeletonGroupScope({required super.child});

  static bool isInside(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SkeletonGroupScope>() != null;

  @override
  bool updateShouldNotify(_SkeletonGroupScope oldWidget) => false;
}

/// Drives a single shared opacity pulse for all [SkeletonBox] widgets inside [child] and exposes
/// one accessible "Loading" semantics node for the whole placeholder block.
class SkeletonGroup extends StatefulWidget {
  const SkeletonGroup({super.key, required this.child, this.semanticLabel});

  final Widget child;
  final String? semanticLabel;

  @override
  State<SkeletonGroup> createState() => _SkeletonGroupState();
}

class _SkeletonGroupState extends State<SkeletonGroup>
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
    final scoped = _SkeletonGroupScope(child: widget.child);
    final label = widget.semanticLabel ?? context.l10n.loadingLabel;
    final body = MediaQuery.disableAnimationsOf(context)
        ? scoped
        : FadeTransition(
            opacity: Tween<double>(begin: 0.5, end: 1).animate(_controller),
            child: scoped,
          );

    return Semantics(label: label, excludeSemantics: true, child: body);
  }
}

/// A pulsing grey block shown while data loads. Inside a [SkeletonGroup] it shares the parent
/// controller instead of creating its own animation controller.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height = 16,
    this.radius = AppRadius.md,
  });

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
      child: SizedBox(width: width, height: height),
    );

    if (_SkeletonGroupScope.isInside(context)) {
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

/// Placeholder rows (avatar + two lines) for a list that is loading.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return SkeletonGroup(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.s4),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s4),
        itemBuilder: (_, _) => const Row(
          children: [
            SkeletonBox(width: 40, height: 40, radius: 20),
            SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(height: 14),
                  SizedBox(height: AppSpacing.s2),
                  SkeletonBox(width: 120, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
