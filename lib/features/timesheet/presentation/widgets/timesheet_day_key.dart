import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/timesheet_day_look.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/widgets/timesheet_day_sign.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// One day on the calendar of a person's month: its number and the sign of what the day was. With
/// [onTap] it is a key with an edge that opens the mark of the day; without, a flat plate.
class TimesheetDayKey extends StatelessWidget {
  const TimesheetDayKey({
    super.key,
    required this.date,
    required this.look,
    required this.isToday,
    required this.onTap,
  });

  final DateTime date;

  /// `null`: nothing is known about the day (a mentor had no lessons).
  final TimesheetDayLook? look;
  final bool isToday;

  /// `null`: the day cannot be marked (a mentor, a checked month, an approved salary).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final look = this.look;
    final plate = look?.plate(colors);
    final foreground =
        plate?.foreground ??
        (date.weekday == DateTime.sunday
            ? colors.errorText
            : theme.colorScheme.onSurfaceVariant);
    final label = [
      MaterialLocalizations.of(context).formatFullDate(date),
      ?look?.label,
    ].join(', ');
    final face = SizedBox(
      height: AppCalendarKey.faceHeight,
      child: Center(
        // A big system font shrinks to the key instead of running out of it.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${date.day}',
                maxLines: 1,
                style: theme.textTheme.titleSmall?.copyWith(color: foreground),
              ),
              if (look != null && plate != null)
                TimesheetDaySign(look: look, color: foreground),
            ],
          ),
        ),
      ),
    );
    final border = isToday ? colors.selectedBorder : null;
    if (onTap == null) {
      return Semantics(
        // Its own node: the plates of a month would be read out as one long text.
        container: true,
        label: label,
        excludeSemantics: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: plate?.background,
            borderRadius: AppRadius.keyBorder,
            border: border == null ? null : Border.all(color: border),
          ),
          child: face,
        ),
      );
    }
    return EdgePressable(
      onTap: onTap,
      face: plate?.background ?? colors.secondaryFill,
      edge: colors.secondaryEdge,
      border: border,
      borderRadius: AppRadius.keyBorder,
      semanticLabel: label,
      child: face,
    );
  }
}
