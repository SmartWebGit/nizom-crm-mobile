import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// One step of an [AppTimeline]: what happened, and under it when (and who).
typedef TimelineStep = ({String title, String meta});

/// What happened to one thing step by step, the oldest first (the web's timelines of an SMS and of
/// a salary record). The last step is where it is now: its dot is in the accent colour.
class AppTimeline extends StatelessWidget {
  const AppTimeline({super.key, required this.steps});

  final List<TimelineStep> steps;

  static const double _dot = AppSpacing.s2;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, step) in steps.indexed)
          Stack(
            children: [
              if (index < steps.length - 1)
                Positioned(
                  left: (_dot - AppSizes.border) / 2,
                  top: AppSpacing.s3,
                  bottom: -AppSpacing.s1h,
                  child: ColoredBox(
                    color: colors.border,
                    child: const SizedBox(width: AppSizes.border),
                  ),
                ),
              Padding(
                padding: EdgeInsets.only(
                  bottom: index < steps.length - 1 ? AppSpacing.s3 : 0,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.s1h),
                      child: Container(
                        width: _dot,
                        height: _dot,
                        decoration: BoxDecoration(
                          color: index == steps.length - 1
                              ? colors.primaryFill
                              : colors.neutral,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(step.title, style: theme.textTheme.bodyMedium),
                          if (step.meta.isNotEmpty)
                            Text(
                              step.meta,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }
}
