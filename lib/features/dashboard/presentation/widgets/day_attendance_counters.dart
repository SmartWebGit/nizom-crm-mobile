import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_attendance.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_counter_plate.dart';

/// The day's totals over every group: came of how many, late, absent (as on the staff home).
class DayAttendanceCounters extends StatelessWidget {
  const DayAttendanceCounters({super.key, required this.summary});

  final DayAttendanceSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return Row(
      children: [
        Expanded(
          child: TodayCounterPlate(
            icon: LucideIcons.userCheck,
            iconFace: colors.successFill,
            iconEdge: colors.successEdge,
            iconColor: colors.onSuccess,
            label: l10n.deskArrivedOf(
              summary.totalArrived,
              summary.totalStudents,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s1h),
        Expanded(
          child: TodayCounterPlate(
            icon: LucideIcons.clock,
            iconFace: colors.warningFill,
            iconEdge: colors.warningEdge,
            iconColor: colors.onWarning,
            label: l10n.deskLateCount(summary.totalLate),
          ),
        ),
        const SizedBox(width: AppSpacing.s1h),
        Expanded(
          child: TodayCounterPlate(
            icon: LucideIcons.userX,
            iconFace: colors.errorFill,
            iconEdge: colors.errorEdge,
            iconColor: colors.onSuccess,
            label: l10n.deskAbsentCount(summary.totalAbsent),
            state: summary.totalAbsent > 0
                ? TileState.problem
                : TileState.normal,
          ),
        ),
      ],
    );
  }
}
