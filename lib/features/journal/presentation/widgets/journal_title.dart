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

/// App bar title, centred (DESIGN.md, "Журнал · день"): the group in 18/800, and under it what is on
/// screen. In the day view: the weekday, date and start of the lesson, and "today" when it is
/// ("Wed, 25 Nov · 14:00 · today"). In the month view: the month ("November 2026"). "Journal"
/// until the group's name is known.
class JournalTitle extends ConsumerWidget {
  const JournalTitle({super.key, required this.groupId});

  final int groupId;

  static String _subtitle(JournalDay day, BuildContext context) {
    final l10n = context.l10n;
    final lessonDate = day.date;
    final date = lessonDate == null
        ? l10n.notSpecified
        : formatDayMonthShort(l10n, lessonDate);
    final weekday = day.weekday?.shortLabel(l10n);
    return [
      if (weekday != null) '$weekday, $date' else date,
      ?day.startTime,
      if (isDushanbeToday(lessonDate)) l10n.dateToday.toLowerCase(),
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
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        if (subtitle != null)
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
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
