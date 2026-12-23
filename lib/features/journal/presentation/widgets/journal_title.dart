import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_block.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_period.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_view.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_periods_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_type_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';

/// App bar title, centred (DESIGN.md, "Журнал · день"): the group in 18/800, and under it what is on
/// screen. In the day view: the weekday, date and start of the lesson, and "today" when it is
/// ("Wed, 25 Nov · 14:00 · today"). In the month view: the month ("November 2026") or the lesson
/// block ("Block 2: 15–20 December"). "Journal" until the group's name is known.
class JournalTitle extends ConsumerWidget {
  const JournalTitle({super.key, required this.groupId});

  final int groupId;

  static String _subtitle(JournalDay day, BuildContext context) {
    final l10n = context.l10n;
    final lessonDate = day.date;
    return [
      formatLessonDay(l10n, lessonDate, day.weekday) ?? l10n.notSpecified,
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
        ? _periodLines(context, ref)
        : _dayLines(context, ref);
    if (name == null || name.isEmpty) return Text(context.l10n.journalTitle);

    final theme = Theme.of(context);
    final exam = view == JournalView.day && _isExam(ref);
    final periods = view == JournalView.month
        ? ref.watch(journalPeriodsProvider(groupId)).value ?? const []
        : const <JournalPeriod>[];
    final lines = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (exam) ...[
              const SizedBox(width: AppSpacing.s1h),
              const JournalTypeBadge(type: LessonType.exam),
            ],
          ],
        ),
        if (subtitle != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (periods.length > 1)
                Icon(
                  LucideIcons.chevronDown,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
            ],
          ),
      ],
    );
    if (periods.length < 2) return lines;

    // The month or the block is picked from the title: the table keeps the whole screen.
    return Semantics(
      button: true,
      hint: periods.first is JournalBlock
          ? context.l10n.journalPickBlock
          : context.l10n.journalPickMonth,
      child: Builder(
        // The menu hangs from the title itself, so it needs the title's own context.
        builder: (anchor) => InkWell(
          enableFeedback: false,
          borderRadius: AppRadius.mdBorder,
          onTap: () => _pickPeriod(anchor, ref, periods),
          child: lines,
        ),
      ),
    );
  }

  Future<void> _pickPeriod(
    BuildContext anchor,
    WidgetRef ref,
    List<JournalPeriod> periods,
  ) async {
    final l10n = anchor.l10n;
    final picked = await showAppMenu<JournalPeriod>(
      anchor,
      items: [
        for (final period in periods.reversed)
          AppMenuItem(value: period, label: period.label(l10n)),
      ],
    );
    if (picked == null) return;
    ref.read(journalNavProvider(groupId).notifier).selectPeriod(picked);
  }

  /// The type on screen: the one picked in the lesson sheet, else the saved one.
  bool _isExam(WidgetRef ref) {
    final lesson = ref.watch(journalActiveLessonProvider(groupId)).value;
    if (lesson == null) return false;
    final key = (groupId: groupId, lessonId: lesson.id);
    final picked = ref.watch(
      journalDraftProvider(key).select((draft) => draft.lessonType),
    );
    final saved = ref.watch(journalDayProvider(key)).value?.type;
    return (picked ?? saved) == LessonType.exam;
  }

  (String?, String?) _dayLines(BuildContext context, WidgetRef ref) {
    final lesson = ref.watch(journalActiveLessonProvider(groupId)).value;
    final day = lesson == null
        ? null
        : ref
              .watch(
                journalDayProvider((groupId: groupId, lessonId: lesson.id)),
              )
              .value;
    if (day == null) return (null, null);
    return (day.groupName, _subtitle(day, context));
  }

  (String?, String?) _periodLines(BuildContext context, WidgetRef ref) {
    final period = ref.watch(journalActivePeriodProvider(groupId)).value;
    if (period == null) return (null, null);
    final grid = ref
        .watch(journalGridProvider((groupId: groupId, period: period)))
        .value;
    final label = period.label(context.l10n);
    return (
      grid?.groupName,
      grid == null
          ? label
          : '$label · ${context.l10n.journalLessonsCount(grid.lessons.length)}',
    );
  }
}
