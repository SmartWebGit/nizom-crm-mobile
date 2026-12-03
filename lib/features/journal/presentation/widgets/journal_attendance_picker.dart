import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/attendance_chip.dart';

/// The four attendance statuses side by side, two in a row, for the cell sheet: the chosen one has
/// a ring, the others are dimmed. In the day list the chip cycles on a tap; in a sheet there is
/// room to show all of them, so the person picks one directly.
class JournalAttendancePicker extends StatelessWidget {
  const JournalAttendancePicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  /// `null`: not marked yet, nothing has a ring.
  final AttendanceStatus? value;
  final ValueChanged<AttendanceStatus> onChanged;

  static const double _ring = 2;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final optionWidth = (constraints.maxWidth - AppSpacing.s2) / 2;
        return Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s2,
          children: [
            for (final status in AttendanceStatus.values)
              Semantics(
                selected: status == value,
                child: Opacity(
                  opacity: value == null || status == value ? 1 : 0.55,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: StadiumBorder(
                        side: BorderSide(
                          width: _ring,
                          color: status == value
                              ? colors.primaryText
                              : Colors.transparent,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(_ring),
                      child: AttendanceChip(
                        status: status,
                        width: optionWidth - _ring * 2,
                        onTap: () => onChanged(status),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
