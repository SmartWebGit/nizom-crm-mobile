import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_view.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';

/// App bar title: the group, and under it what is on screen. In the day view: the weekday, date and
/// time of the lesson ("Mon, 10.11.2026 · 14:00 — 15:30"). In the month view: the month
/// ("November 2026"). "Journal" until the group's name is known.
class JournalTitle extends ConsumerWidget {
  const JournalTitle({super.key, required this.groupId});

  final int groupId;

  static String _subtitle(JournalDay day, BuildContext context) {
    final date = formatDate(day.date);
    final weekday = day.weekday?.shortLabel(context.l10n);
    final time = day.timeRange;
    return [
      if (weekday != null) '$weekday, $date' else date,
      ?time,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(
      journalNavProvider(groupId).select((state) => state.view),
    );
    final (name, subtitle) = view == JournalView.month
        ? _monthLines(context, ref)
        : _dayLines(context, ref);
    if (name == null || name.isEmpty) return Text(context.l10n.journalTitle);

    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall,
        ),
        if (subtitle != null)
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  (String?, String?) _dayLines(BuildContext context, WidgetRef ref) {
    final lesson = ref.watch(journalActiveLessonProvider(groupId)).valueOrNull;
    final day = lesson == null
        ? null
        : ref
              .watch(
                journalDayProvider((groupId: groupId, lessonId: lesson.id)),
              )
              .valueOrNull;
    if (day == null) return (null, null);
    return (day.groupName, _subtitle(day, context));
  }

  (String?, String?) _monthLines(BuildContext context, WidgetRef ref) {
    final month = ref.watch(journalActiveMonthProvider(groupId)).valueOrNull;
    if (month == null) return (null, null);
    final grid = ref
        .watch(journalGridProvider((groupId: groupId, month: month)))
        .valueOrNull;
    return (
      grid?.groupName,
      formatMonthYear(context.l10n, month.month, month.year),
    );
  }
}
