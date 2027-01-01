import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_today.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_lesson_text.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_live_badge.dart';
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
                    child: TodayLiveBadge(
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
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(color: onFace),
              ),
            const SizedBox(height: AppSpacing.s3),
            EdgePressable(
              onTap: onOpenJournal,
              face: colors.card,
              edge: colors.secondaryEdge,
              edgeHeight: AppSizes.edge,
              child: SizedBox(
                height: AppSizes.buttonMedium,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s3,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        LucideIcons.check,
                        color: colors.primaryText,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.s2),
                      Flexible(
                        child: Text(
                          l10n.todayOpenJournal,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelLarge?.copyWith(
                            color: colors.primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
