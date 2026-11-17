import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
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

/// Segmented control for 2–4 options that switch a *mode* (language, theme, list view): a gray
/// track with a raised "thumb" under the selected option. Not the same thing as filter chips
/// (a pill that opens a choice) or tabs (text with an underline that switch parts of a screen).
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

  static const double _height = 42;
  static const double _padding = 3;
  static const double _thumbRadius = 9;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final thumb = isDark ? scheme.outlineVariant : scheme.surface;

    return Container(
      padding: const EdgeInsets.all(_padding),
      decoration: BoxDecoration(
        color: context.appColors.muted,
        borderRadius: AppRadius.mdBorder,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          for (var i = 0; i < segments.length; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(
              child: _SegmentButton(
                segment: segments[i],
                selected: segments[i].value == selected,
                thumbColor: thumb,
                onTap: () => onChanged(segments[i].value),
                radius: _thumbRadius,
                height: _height,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SegmentButton<T> extends StatelessWidget {
  const _SegmentButton({
    required this.segment,
    required this.selected,
    required this.thumbColor,
    required this.onTap,
    required this.radius,
    required this.height,
  });

  final AppSegment<T> segment;
  final bool selected;
  final Color thumbColor;
  final VoidCallback onTap;
  final double radius;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = selected ? scheme.onSurface : scheme.onSurfaceVariant;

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
          child: AnimatedContainer(
            duration: AppMotion.resolve(context, AppMotion.base),
            curve: AppMotion.curve,
            height: height,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
            decoration: BoxDecoration(
              color: selected ? thumbColor : Colors.transparent,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (segment.icon != null) ...[
                  Icon(segment.icon, size: 18, color: color),
                  const SizedBox(width: 6),
                ],
                if (segment.leading != null) ...[
                  segment.leading!,
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    segment.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
