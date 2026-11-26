import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_today.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

import 'today_lesson_text.dart';

/// One lesson of today: the start time on the left, the group and its room, a badge on the right
/// (marked · 9/10, now, in 1 h 30, not marked). The lesson going on is the "selected" row.
class TodayLessonRow extends StatelessWidget {
  const TodayLessonRow({super.key, required this.lesson, required this.onTap});

  final TodayLesson lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final now = lesson.phase == TodayPhase.now;
    final details = lesson.details(l10n);

    final badge = switch (lesson.phase) {
      TodayPhase.marked => StatusBadge(
        label: l10n.todayBadgeMarked(
          lesson.presentCount ?? 0,
          lesson.markedCount ?? 0,
        ),
        tone: AppTone.success,
      ),
      TodayPhase.unmarked => StatusBadge(
        label: l10n.todayBadgeUnmarked,
        tone: AppTone.warning,
      ),
      TodayPhase.now => StatusBadge(
        label: l10n.todayBadgeNow,
        tone: AppTone.info,
        solid: true,
      ),
      TodayPhase.upcoming => StatusBadge(
        label: lesson.startsIn(l10n),
        tone: AppTone.neutral,
      ),
    };

    return AppTile(
      title: lesson.groupName,
      subtitle: details.isEmpty ? null : details,
      state: now ? TileState.selected : TileState.normal,
      onTap: onTap,
      leading: SizedBox(
        width: 48,
        child: Text(
          lesson.startText,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: now ? colors.primaryText : null,
          ),
        ),
      ),
      trailing: Padding(
        padding: const EdgeInsets.only(left: AppSpacing.s1),
        child: badge,
      ),
    );
  }
}
