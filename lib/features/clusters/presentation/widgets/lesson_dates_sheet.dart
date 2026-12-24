import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/lesson_dates_pick.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/lesson_mentor_pills.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/lesson_weekday_keys.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_days_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_month_calendar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/initials_avatar.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// The lesson dates of a subgroup in a month calendar: a tap picks a day or drops it, a key under
/// the calendar does it for all such days of the month, "Done · N" returns the days. Closing the
/// sheet any other way keeps the old ones.
///
/// A team of two or more shares the days (the web's `MentorChips` and `LessonDatesCalendar`): pick
/// a mentor on top, then tap their days; the initials under a day say whose it is.
class LessonDatesSheet extends StatefulWidget {
  const LessonDatesSheet({
    super.key,
    required this.initial,
    required this.first,
    required this.last,
    this.mentors = const [],
  });

  final LessonDatesPick initial;
  final DateTime first;
  final DateTime last;
  final List<GroupMentor> mentors;

  /// Opens the sheet; `null` when it was closed without "Done".
  static Future<LessonDatesPick?> show(
    BuildContext context, {
    required LessonDatesPick initial,
    required DateTime first,
    required DateTime last,
    List<GroupMentor> mentors = const [],
  }) => showAppSheet<LessonDatesPick>(
    context,
    guarded: true,
    builder: (_) => LessonDatesSheet(
      initial: initial,
      first: first,
      last: last,
      mentors: mentors,
    ),
  );

  @override
  State<LessonDatesSheet> createState() => _LessonDatesSheetState();
}

class _LessonDatesSheetState extends State<LessonDatesSheet> {
  late LessonDatesPick _pick = widget.initial;

  /// Whose days are being picked; `null`: "auto".
  int? _mentorId;

  /// The month to open on: that of the first picked day, else of the first day allowed.
  late final DateTime _initialMonth = switch (_pick.sorted.firstOrNull) {
    final day? when !day.isBefore(widget.first) => day,
    _ => widget.first,
  };
  late DateTime _month = DateTime(_initialMonth.year, _initialMonth.month);

  bool get _shared => widget.mentors.length > 1;

  void _change(LessonDatesPick pick) => setState(() => _pick = pick);

  AppCalendarMark? _markOf(DateTime day) {
    final mentorId = _pick.mentorByDate[day];
    final mentor = widget.mentors
        .where((mentor) => mentor.id == mentorId)
        .firstOrNull;
    return mentor == null
        ? null
        : (
            text: InitialsAvatar.initialsOf(mentor.fullName),
            label: mentor.fullName,
          );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const gap = SizedBox(height: AppSpacing.s4);
    return UnsavedSheetGuard(
      values: () => [
        for (final day in _pick.sorted) (day, _pick.mentorByDate[day]),
      ],
      child: AppSheetFrame(
        title: l10n.clustersSubgroupDates,
        subtitle: l10n.clustersDatesHint,
        gap: AppSpacing.s3,
        footer: AppButton(
          label: l10n.clustersDatesDone(_pick.dates.length),
          onPressed: () => Navigator.of(context).pop(_pick),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_shared) ...[
              LessonMentorPills(
                mentors: widget.mentors,
                pick: _pick,
                selected: _mentorId,
                onSelected: (id) => setState(() => _mentorId = id),
              ),
              gap,
            ],
            AppMonthCalendar(
              initial: _initialMonth,
              first: widget.first,
              last: widget.last,
              isSelected: _pick.dates.contains,
              markOf: _shared ? _markOf : null,
              onPicked: (day) => _change(_pick.toggle(day, _mentorId)),
              onMonthShown: (month) => setState(() => _month = month),
            ),
            gap,
            LessonWeekdayKeys(
              month: _month,
              first: widget.first,
              last: widget.last,
              pick: _pick,
              mentorId: _mentorId,
              onChanged: _change,
            ),
          ],
        ),
      ),
    );
  }
}
