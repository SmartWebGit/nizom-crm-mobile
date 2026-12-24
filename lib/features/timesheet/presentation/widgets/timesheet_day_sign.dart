import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/timesheet_day_look.dart';

/// The sign of a day: a tick, the letter of a reason, the hours. The same one stands under the
/// number on the calendar and next to the words in the legend.
class TimesheetDaySign extends StatelessWidget {
  const TimesheetDaySign({super.key, required this.look, required this.color});

  final TimesheetDayLook look;
  final Color color;

  static const double size = 14;

  @override
  Widget build(BuildContext context) => look.icon != null
      ? Icon(look.icon, size: size, color: color)
      : Text(
          look.sign ?? '',
          maxLines: 1,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
        );
}
