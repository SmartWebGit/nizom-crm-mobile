import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_today.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_lesson_text.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// The lesson going on now (or the next one): a blue card with an edge, "● Идёт · ещё 34 мин",
/// the time on the right, the group in 22/800, room and students, and a white "Open journal".
class TodayHeroCard extends StatelessWidget {
  const TodayHeroCard({
    super.key,
    required this.lesson,
    required this.onOpenJournal,
  });

  final TodayLesson lesson;
  final VoidCallback onOpenJournal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final onFace = colors.onSuccess;
    final live = lesson.phase == TodayPhase.now;
    final details = lesson.details(l10n);

    return EdgePressable(
      onTap: null,
      face: colors.primaryFill,
      edge: colors.primaryEdge,
      borderRadius: AppRadius.lgBorder,
      edgeHeight: 4,
      semanticsButton: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _LiveBadge(
                      text: live
                          ? l10n.todayLiveLeft(lesson.minutesToEnd)
                          : '${l10n.todayNextLesson} · ${lesson.startsIn(l10n)}',
                      live: live,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s2),
                Text(
                  lesson.rangeText,
                  style: textTheme.bodyMedium?.copyWith(
                    color: onFace,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s2h),
            Text(
              lesson.groupName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.headlineSmall?.copyWith(color: onFace),
            ),
            if (details.isNotEmpty)
              Text(
                details,
                style: textTheme.bodySmall?.copyWith(
                  color: onFace.withValues(alpha: 0.85),
                ),
              ),
            const SizedBox(height: AppSpacing.s3),
            EdgePressable(
              onTap: onOpenJournal,
              face: colors.card,
              edge: colors.secondaryEdge,
              edgeHeight: AppSizes.edge,
              child: SizedBox(
                height: AppSizes.buttonMedium,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_rounded,
                      color: colors.primaryText,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    Text(
                      l10n.todayOpenJournal,
                      style: textTheme.labelLarge?.copyWith(
                        color: colors.primaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "● Идёт · ещё 34 мин" on a translucent white plate.
class _LiveBadge extends StatelessWidget {
  const _LiveBadge({required this.text, required this.live});

  final String text;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
      decoration: BoxDecoration(
        color: colors.onSuccess.withValues(alpha: 0.18),
        borderRadius: AppRadius.smBorder,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (live) ...[
            Container(
              width: AppSpacing.s1h,
              height: AppSpacing.s1h,
              decoration: BoxDecoration(
                color: colors.snackSuccess,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.s1h),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSuccess,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
