import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// One lesson in a schedule or "upcoming lessons" list: start and end time on the left, subject
/// and teacher · room in the middle, an optional status or chevron on the right, and a 4 dp stripe
/// in the subject color on the left edge (the stripe is only used on lesson cards).
///
/// [highlighted] marks the next lesson with a primary border.
class LessonCard extends StatelessWidget {
  const LessonCard({
    super.key,
    required this.start,
    required this.end,
    required this.title,
    required this.subtitle,
    required this.subject,
    this.trailing,
    this.highlighted = false,
    this.onTap,
  });

  /// Already formatted by the caller (`lib/core/utils/date.dart`), for example `14:00`.
  final String start;

  /// Second line of the time column: the end time, or a day label (`Сегодня`) in short lists.
  final String end;
  final String title;
  final String subtitle;

  /// Stripe color: `context.appColors.subject(slot)`.
  final SubjectColor subject;
  final Widget? trailing;
  final bool highlighted;
  final VoidCallback? onTap;

  static const double stripeWidth = 4;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const tabular = [FontFeature.tabularFigures()];

    return Material(
      color: scheme.surfaceContainer,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgBorder,
        side: BorderSide(
          color: highlighted ? scheme.primary : scheme.outlineVariant,
          width: highlighted ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.rowTall),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(
                  color: subject.color,
                  child: const SizedBox(width: stripeWidth),
                ),
                const SizedBox(width: AppSpacing.s4),
                SizedBox(
                  width: 52,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        start,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: tabular,
                        ),
                      ),
                      Text(
                        end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w400,
                          fontFeatures: tabular,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.s3,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: AppSpacing.s2),
                  Center(child: trailing),
                ],
                const SizedBox(width: AppSpacing.s3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
