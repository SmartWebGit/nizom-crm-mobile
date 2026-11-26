import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// One option of an [AppSegmented].
class AppSegment<T> {
  const AppSegment({
    required this.value,
    required this.label,
    this.icon,
    this.leading,
  });

  final T value;
  final String label;
  final IconData? icon;

  /// Any widget before the label (a flag, say); drawn after [icon] when both are given.
  final Widget? leading;
}

/// Segmented control for 2–4 options that switch a *mode* (language, theme, day / month, year): a
/// grey track (radius 11, inset 3) with a raised thumb under the selected option — white with a
/// 2 px edge in light, a lighter slate in dark (DESIGN.md, "AppSegmented"). Choosing ticks. Not the
/// same thing as folder tabs (parts of a screen) or filter chips (a pill that opens a choice).
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  static const double _padding = 3;
  static const double _height = AppSizes.segmented - _padding * 2;
  static const double _thumbRadius = AppRadius.sm;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final count = segments.length;
    final selectedIndex = segments.indexWhere((s) => s.value == selected);

    return Container(
      padding: const EdgeInsets.all(_padding),
      decoration: BoxDecoration(
        color: colors.track,
        borderRadius: AppRadius.keyBorder,
      ),
      child: Stack(
        children: [
          if (selectedIndex >= 0)
            Positioned.fill(
              child: _Thumb(
                index: selectedIndex,
                count: count,
                color: colors.thumb,
                edge: colors.thumbEdge,
                radius: _thumbRadius,
              ),
            ),
          Row(
            children: [
              for (var i = 0; i < count; i++)
                Expanded(
                  child: _SegmentButton(
                    segment: segments[i],
                    selected: i == selectedIndex,
                    onTap: () {
                      if (i == selectedIndex) return;
                      AppHaptics.tick();
                      onChanged(segments[i].value);
                    },
                    radius: _thumbRadius,
                    height: _height,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The raised plate under the selected option. It slides from option to option instead of
/// jumping, so the eye follows the choice.
class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.index,
    required this.count,
    required this.color,
    required this.edge,
    required this.radius,
  });

  final int index;
  final int count;
  final Color color;
  final Color edge;
  final double radius;

  @override
  Widget build(BuildContext context) {
    // -1 is the left edge, 1 the right edge of the track.
    final x = count == 1 ? 0.0 : -1 + 2 * index / (count - 1);
    return AnimatedAlign(
      alignment: Alignment(x, 0),
      duration: AppMotion.resolve(context, AppMotion.base),
      curve: AppMotion.curve,
      child: FractionallySizedBox(
        widthFactor: 1 / count,
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSizes.edgeTile),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [
                BoxShadow(
                  color: edge,
                  offset: const Offset(0, AppSizes.edgeTile),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentButton<T> extends StatelessWidget {
  const _SegmentButton({
    required this.segment,
    required this.selected,
    required this.onTap,
    required this.radius,
    required this.height,
  });

  final AppSegment<T> segment;
  final bool selected;
  final VoidCallback onTap;
  final double radius;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final target = selected ? scheme.onSurface : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: segment.label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          child: SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
              // The label color follows the thumb instead of switching at once.
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: target),
                duration: AppMotion.resolve(context, AppMotion.base),
                curve: AppMotion.curve,
                builder: (context, color, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (segment.icon != null) ...[
                      Icon(segment.icon, size: 16, color: color),
                      const SizedBox(width: AppSpacing.s1h),
                    ],
                    if (segment.leading != null) ...[
                      segment.leading!,
                      const SizedBox(width: AppSpacing.s1h),
                    ],
                    Flexible(
                      child: Text(
                        segment.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
