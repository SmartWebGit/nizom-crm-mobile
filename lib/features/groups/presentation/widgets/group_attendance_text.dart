import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';

/// Attendance in percent in a row of the group: red when it is low, a dash when nothing is marked.
class GroupAttendanceText extends StatelessWidget {
  const GroupAttendanceText(this.percent, {super.key});

  final int? percent;

  /// Under this the figure is red.
  static const int low = 75;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = percent;
    return Text(
      value == null ? '—' : '$value%',
      style: theme.textTheme.bodyMedium?.copyWith(
        color: value == null
            ? theme.colorScheme.onSurfaceVariant
            : value < low
            ? context.appColors.errorText
            : theme.colorScheme.onSurface,
      ),
    );
  }
}
