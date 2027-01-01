import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';

/// One segment of [AppSegmented]: its label (and icon), on the moving thumb when selected.
class AppSegmentButton<T> extends StatelessWidget {
  const AppSegmentButton({
    super.key,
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
          enableFeedback: false,
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          child: SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
              // The label color follows the spring thumb instead of snapping.
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: target),
                duration: AppMotion.resolve(context, AppMotion.micro),
                curve: AppMotion.standard,
                child: segment.leading,
                builder: (context, color, leading) => Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (segment.icon != null) ...[
                      Icon(segment.icon, size: 16, color: color),
                      const SizedBox(width: AppSpacing.s1h),
                    ],
                    if (leading != null) ...[
                      leading,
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
