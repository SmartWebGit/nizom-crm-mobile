import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/lesson_dates_pick.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/lesson_dates_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_picker_field.dart';

/// "Lesson dates" in a subgroup's form: how many days are picked and the first of them; a tap opens
/// the calendar. Days from tomorrow on (Dushanbe): the server changes nothing earlier, and refuses
/// a day outside the cluster group's term (`nizom-docs/api/clusters.md` §3).
class LessonDatesField extends StatelessWidget {
  const LessonDatesField({
    super.key,
    required this.value,
    required this.onChanged,
    this.mentors = const [],
    this.termStart,
    this.termEnd,
    this.missing = false,
    this.enabled = true,
  });

  final LessonDatesPick value;
  final ValueChanged<LessonDatesPick> onChanged;

  /// The team that shares the days; one mentor (or none) has nothing to share.
  final List<GroupMentor> mentors;

  /// The cluster group's term, when it is known; without an end two years ahead are offered.
  final DateTime? termStart;
  final DateTime? termEnd;

  /// The form was sent without a date.
  final bool missing;
  final bool enabled;

  static const _yearsAhead = 2;

  Future<void> _open(BuildContext context) async {
    final today = parseDate(dushanbeToday())!;
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final start = parseDay(termStart);
    final first = start != null && start.isAfter(tomorrow) ? start : tomorrow;
    final end = parseDay(termEnd) ?? DateTime(today.year + _yearsAhead, 12, 31);
    final picked = await LessonDatesSheet.show(
      context,
      initial: value,
      mentors: mentors,
      first: first,
      // A term that is over leaves nothing to pick; the calendar still needs a range.
      last: end.isBefore(first) ? first : end,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sorted = value.sorted;
    return AppPickerField(
      label: l10n.clustersSubgroupDates,
      icon: LucideIcons.calendarDays,
      hint: l10n.clustersSubgroupDatesNone,
      text: sorted.isEmpty
          ? null
          : '${l10n.clustersSubgroupDatesCount(sorted.length)} · '
                '${formatDate(sorted.first)} – ${formatDate(sorted.last)}',
      errorText: missing && sorted.isEmpty
          ? l10n.clustersSubgroupDatesMissing
          : null,
      enabled: enabled,
      onTap: () => _open(context),
    );
  }
}
