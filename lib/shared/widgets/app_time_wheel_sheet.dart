import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_time_wheel_column.dart';

/// The sheet: the standard header (title and "×"), an hours wheel and a minutes wheel over one soft
/// blue plate that marks the choice, and "Done" at the bottom. Closing it any other way keeps the
/// old value.
class AppTimeWheelSheet extends StatefulWidget {
  const AppTimeWheelSheet({
    super.key,
    required this.title,
    required this.initial,
  });

  final String title;
  final TimeOfDay initial;

  @override
  State<AppTimeWheelSheet> createState() => _TimeWheelSheetState();
}

class _TimeWheelSheetState extends State<AppTimeWheelSheet> {
  /// Five rows of the wheel are visible, the middle one is the choice.
  static const double _wheelHeight = 5 * _rowHeight;

  /// A row as tall as a field, so it is easy to hit with a thumb.
  static const double _rowHeight = AppSizes.field;

  /// Each wheel is as wide as three digits: the numbers sit close to the ":".
  static const double _wheelWidth = 88;

  late int _hour = widget.initial.hour;
  late int _minute = widget.initial.minute;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final material = MaterialLocalizations.of(context);

    return AppSheetFrame(
      title: widget.title,
      footer: AppButton(
        label: context.l10n.done,
        icon: LucideIcons.check,
        onPressed: () =>
            Navigator.of(context).pop(TimeOfDay(hour: _hour, minute: _minute)),
      ),
      child: SizedBox(
        height: _wheelHeight,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // The plate behind the middle row: what is on it is the choice.
            Container(
              height: _rowHeight,
              decoration: BoxDecoration(
                color: colors.primarySoft,
                borderRadius: AppRadius.mdBorder,
                border: Border.all(
                  color: colors.selectedBorder,
                  width: AppSizes.border,
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: _wheelWidth,
                  child: AppTimeWheelColumn(
                    count: TimeOfDay.hoursPerDay,
                    initial: _hour,
                    rowHeight: _rowHeight,
                    semanticLabel: material.timePickerHourModeAnnouncement,
                    onChanged: (hour) => _hour = hour,
                  ),
                ),
                ExcludeSemantics(
                  child: Text(
                    ':',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colors.primaryText,
                    ),
                  ),
                ),
                SizedBox(
                  width: _wheelWidth,
                  child: AppTimeWheelColumn(
                    count: TimeOfDay.minutesPerHour,
                    initial: _minute,
                    rowHeight: _rowHeight,
                    semanticLabel: material.timePickerMinuteModeAnnouncement,
                    onChanged: (minute) => _minute = minute,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
