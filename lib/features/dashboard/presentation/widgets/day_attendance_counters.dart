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
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: TodayCounterPlate(
              icon: LucideIcons.userCheck,
              iconFace: colors.successFill,
              iconEdge: colors.successEdge,
              iconColor: colors.onSuccess,
              value: '${summary.totalArrived}/${summary.totalStudents}',
              label: l10n.deskAttendanceArrivedLabel,
            ),
          ),
          const SizedBox(width: AppSpacing.s1h),
          Expanded(
            child: TodayCounterPlate(
              icon: LucideIcons.clock,
              iconFace: colors.warningFill,
              iconEdge: colors.warningEdge,
              iconColor: colors.onWarning,
              value: '${summary.totalLate}',
              label: l10n.deskAttendanceLateLabel,
            ),
          ),
          const SizedBox(width: AppSpacing.s1h),
          Expanded(
            child: TodayCounterPlate(
              icon: LucideIcons.userX,
              iconFace: colors.errorFill,
              iconEdge: colors.errorEdge,
              iconColor: colors.onSuccess,
              value: '${summary.totalAbsent}',
              label: l10n.deskAttendanceAbsentLabel,
              state: summary.totalAbsent > 0
                  ? TileState.problem
                  : TileState.normal,
            ),
          ),
        ],
      ),
    );
  }
}
