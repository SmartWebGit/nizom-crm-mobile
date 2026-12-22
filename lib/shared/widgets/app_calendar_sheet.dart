import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/sound/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_month_calendar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_choice.dart';

/// The sheet: the standard header (title and "×") and a month calendar. Tapping a day returns it
/// at once. Under the calendar: "Today" (with [showToday], when today can be picked) and "Clear
/// date" (with [canClear]); the cleared date comes back as `SheetChoice(null)`. Closing the sheet
/// any other way returns `null` and keeps the old value.
class AppCalendarSheet extends StatelessWidget {
  const AppCalendarSheet({
    super.key,
    required this.title,
    required this.initial,
    required this.first,
    required this.last,
    this.selected,
    this.startView,
    this.showToday = false,
    this.canClear = false,
  });

  final String title;

  /// The month shown first.
  final DateTime initial;
  final DateTime first;
  final DateTime last;

  /// The day that is filled in now, if any.
  final DateTime? selected;

  /// See [AppMonthCalendar.startView].
  final AppCalendarView? startView;
  final bool showToday;
  final bool canClear;

  void _close(BuildContext context, DateTime? day) =>
      Navigator.of(context).pop(SheetChoice<DateTime>(day));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = parseDate(dushanbeToday())!;
    final todayFits =
        !today.isBefore(DateTime(first.year, first.month, first.day)) &&
        !today.isAfter(DateTime(last.year, last.month, last.day));

    final buttons = [
      if (canClear)
        AppButton(
          label: l10n.calendarClearDate,
          icon: LucideIcons.eraser,
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.medium,
          onPressed: () => _close(context, null),
        ),
      if (showToday && todayFits)
        AppButton(
          label: l10n.calendarToday,
          icon: LucideIcons.calendarCheck,
          variant: AppButtonVariant.outline,
          size: AppButtonSize.medium,
          onPressed: () {
            AppSounds.play(AppSound.tap);
            _close(context, today);
          },
        ),
    ];

    return AppSheetFrame(
      title: title,
      gap: AppSpacing.s3,
      footer: buttons.isEmpty
          ? null
          : Row(
              children: [
                for (var i = 0; i < buttons.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.s2),
                  Expanded(child: buttons[i]),
                ],
              ],
            ),
      child: AppMonthCalendar(
        initial: initial,
        first: first,
        last: last,
        selected: selected,
        startView: startView,
        onPicked: (day) => _close(context, day),
      ),
    );
  }
}
