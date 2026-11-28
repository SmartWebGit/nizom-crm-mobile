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

/// Placeholder rows for a whole screen that is loading: [SkeletonTileList] in its own
/// non-scrolling list with the screen padding.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenH,
        vertical: AppSpacing.s4,
      ),
      child: SkeletonTileList(itemCount: itemCount),
    );
  }
}

/// Loading rows shaped like real `AppTile` rows (DESIGN.md, "Состояния"): a white card with its
/// border, an avatar square, two text bars and a badge on the right, 6 apart. The screen does not
/// jump when the data arrives. Put it where the rows will be (it does not scroll by itself).
class SkeletonTileList extends StatelessWidget {
  const SkeletonTileList({super.key, this.itemCount = 3, this.avatar = true});

  final int itemCount;

  /// `false`: rows that start with text (a time tile is drawn as a square anyway).
  final bool avatar;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SkeletonGroup(
      child: Column(
        children: [
          for (var i = 0; i < itemCount; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.s1h),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: AppRadius.mdBorder,
                border: Border.all(
                  color: colors.border,
                  width: AppSizes.border,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s3,
                  vertical: AppSpacing.s2h,
                ),
                child: Row(
                  children: [
                    if (avatar) ...[
                      const SkeletonBox(
                        width: AppSizes.avatar,
                        height: AppSizes.avatar,
                        radius: AppRadius.avatar,
                      ),
                      const SizedBox(width: AppSpacing.s2h),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FractionallySizedBox(
                            widthFactor: i.isEven ? 0.7 : 0.55,
                            child: const SkeletonBox(height: 12, radius: 6),
                          ),
                          const SizedBox(height: AppSpacing.s1h),
                          FractionallySizedBox(
                            widthFactor: i.isEven ? 0.4 : 0.3,
                            child: const SkeletonBox(height: 10, radius: 5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    const SkeletonBox(
                      width: 40,
                      height: 24,
                      radius: AppRadius.sm,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
