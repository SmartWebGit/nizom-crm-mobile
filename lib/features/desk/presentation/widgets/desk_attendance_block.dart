import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_attendance.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_person_row.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_preview_list.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_counter_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';

/// "Attendance today" of the staff home: came / late / absent over the lessons that have started,
/// and the absent students to ring, the longest streak first. A few rows, the rest on "Show all".
class DeskAttendanceBlock extends StatelessWidget {
  const DeskAttendanceBlock({super.key, required this.attendance});

  final DayAttendance attendance;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final summary = attendance.summary;
    final absent = attendance.absent;

    if (summary.totalStudents == 0) {
      return EmptyState(
        message: l10n.deskAttendanceNoLessonsYet,
        icon: LucideIcons.calendarClock,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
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
        ),
        if (absent.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s1h),
          DeskPreviewList(
            showAllLabel: l10n.deskShowAllAbsent,
            rows: [
              for (final student in absent)
                DeskPersonRow(
                  id: student.studentId,
                  name: student.fullName,
                  caption: student.consecutiveAbsentDays > 1
                      ? l10n.deskAbsentInARow(
                          student.groupName,
                          student.consecutiveAbsentDays,
                        )
                      : student.groupName,
                  phone: student.phoneNumber,
                  alert: student.consecutiveAbsentDays >= 3,
                  onTap: student.studentId > 0
                      ? () => context.push(
                          AppRoutes.studentCard(student.studentId),
                        )
                      : null,
                ),
            ],
          ),
        ],
      ],
    );
  }
}
