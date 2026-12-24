import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/timesheet_day_status.dart';
import 'package:nizom_crm_mobile/core/enums/timesheet_label.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_hours.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// How a day looks on the calendar of a person's month and in its legend: a plate, a sign on it (an
/// icon or a letter, so the color is never alone) and the words.
@immutable
class TimesheetDayLook {
  const TimesheetDayLook({
    required this.label,
    this.tone,
    this.solid = false,
    this.icon,
    this.sign,
  });

  /// The look of [day] of [person].
  factory TimesheetDayLook.of(
    AppLocalizations l10n,
    TimesheetPerson person,
    TimesheetDay day,
  ) {
    final look = TimesheetDayLook._kind(
      l10n,
      person.kindOf(day),
      reason: day.reason,
    );
    if (!person.hasOwnHours(day)) return look;
    return TimesheetDayLook(
      label: l10n.timesheetKindHours,
      tone: look.tone,
      solid: look.solid,
      sign: formatHours(day.hours),
    );
  }

  factory TimesheetDayLook._kind(
    AppLocalizations l10n,
    TimesheetDayKind kind, {
    TimesheetAbsenceReason? reason,
  }) => switch (kind) {
    TimesheetDayKind.worked => TimesheetDayLook(
      label: l10n.timesheetKindWorked,
      tone: AppTone.success,
      icon: LucideIcons.check,
    ),
    TimesheetDayKind.extra => TimesheetDayLook(
      label: l10n.timesheetKindExtra,
      tone: AppTone.success,
      solid: true,
      icon: LucideIcons.check,
    ),
    TimesheetDayKind.absent => TimesheetDayLook._absent(l10n, reason),
    TimesheetDayKind.holiday => TimesheetDayLook(
      label: l10n.timesheetKindHoliday,
      tone: AppTone.warning,
      icon: LucideIcons.partyPopper,
    ),
    TimesheetDayKind.off => TimesheetDayLook(label: l10n.timesheetKindOff),
    TimesheetDayKind.lessonHeld => TimesheetDayLook(
      label: l10n.timesheetKindHeld,
      tone: AppTone.success,
      icon: LucideIcons.check,
    ),
    TimesheetDayKind.lessonUnmarked => TimesheetDayLook(
      label: l10n.timesheetKindUnmarked,
      tone: AppTone.warning,
      sign: '!',
    ),
    TimesheetDayKind.lessonAhead => TimesheetDayLook(
      label: l10n.timesheetKindAhead,
      tone: AppTone.neutral,
      icon: LucideIcons.clock,
    ),
  };

  /// A missed day: the first letter of its reason, as on the web's sheet.
  factory TimesheetDayLook._absent(
    AppLocalizations l10n,
    TimesheetAbsenceReason? reason,
  ) => switch (reason) {
    null => TimesheetDayLook(
      label: l10n.timesheetKindAbsent,
      tone: AppTone.error,
      icon: LucideIcons.x,
    ),
    TimesheetAbsenceReason.sick => TimesheetDayLook(
      label: reason.label(l10n),
      tone: AppTone.info,
      sign: l10n.timesheetReasonSickShort,
    ),
    TimesheetAbsenceReason.leave => TimesheetDayLook(
      label: reason.label(l10n),
      tone: AppTone.neutral,
      sign: l10n.timesheetReasonLeaveShort,
    ),
    TimesheetAbsenceReason.truancy => TimesheetDayLook(
      label: reason.label(l10n),
      tone: AppTone.error,
      sign: l10n.timesheetReasonTruancyShort,
    ),
    TimesheetAbsenceReason.other => TimesheetDayLook(
      label: reason.label(l10n),
      tone: AppTone.warning,
      sign: l10n.timesheetReasonOtherShort,
    ),
  };

  /// What a legend and a screen reader say.
  final String label;

  /// The color of the plate; `null`: a plain day off.
  final AppTone? tone;

  /// The full color instead of the soft one: work on top of the schedule.
  final bool solid;
  final IconData? icon;

  /// A letter or a number in place of the [icon].
  final String? sign;

  /// The plate and what is drawn on it; `null` for a plain day.
  ToneColors? plate(AppColors colors) => switch (tone) {
    null => null,
    AppTone.success when solid => ToneColors(
      colors.successFill,
      colors.onSuccess,
    ),
    final tone => colors.soft(tone),
  };
}
