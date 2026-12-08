import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// One day of [AppMonthCalendar], drawn as a key of the tactile kit (like a journal status key):
/// - an ordinary day: grey key with an edge, Sundays in red;
/// - today: soft blue key with a blue border;
/// - the picked day: blue key, white number;
/// - outside the allowed range: no key, a faded number that cannot be tapped.
class AppCalendarDayCell extends StatelessWidget {
  const AppCalendarDayCell({
    super.key,
    required this.day,
    required this.enabled,
    required this.selected,
    required this.today,
    required this.label,
    required this.onTap,
  });

  final DateTime day;
  final bool enabled;
  final bool selected;
  final bool today;

  /// The full date for screen readers.
  final String label;
  final VoidCallback onTap;

  /// The face of the key: with its 2 px edge the key is 44, the smallest tap area.
  static const double keyHeight = AppSizes.minTouch - AppSizes.edgeTile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final isSunday = day.weekday == DateTime.sunday;
    final numberStyle = theme.textTheme.titleSmall;

    if (!enabled) {
      return Semantics(
        enabled: false,
        label: label,
        excludeSemantics: true,
        child: SizedBox(
          height: keyHeight + AppSizes.edgeTile,
          child: Center(
            child: Text(
              '${day.day}',
              style: numberStyle?.copyWith(
                color: colors.onDisabled,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    final (Color face, Color edge, Color? border, Color number) = selected
        ? (colors.primaryFill, colors.primaryEdge, null, colors.onSuccess)
        : today
        ? (
            colors.primarySoft,
            colors.selectedBorder,
            colors.selectedBorder,
            colors.primaryText,
          )
        : (
            colors.secondaryFill,
            colors.secondaryEdge,
            null,
            isSunday ? colors.errorText : scheme.onSurface,
          );

    return EdgePressable(
      onTap: () {
        AppSounds.select();
        onTap();
      },
      face: face,
      edge: edge,
      border: border,
      borderRadius: AppRadius.keyBorder,
      selected: selected,
      semanticLabel: label,
      child: SizedBox(
        height: keyHeight,
        child: Center(
          child: Text(
            '${day.day}',
            style: numberStyle?.copyWith(
              color: number,
              fontWeight: selected || today ? FontWeight.w800 : FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
