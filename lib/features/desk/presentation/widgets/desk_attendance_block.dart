import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/desk/domain/day_attendance.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_person_row.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_counter_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';

/// "Attendance today" of the staff home: came / late / absent over the lessons that have started,
/// and the absent students to ring, the longest streak first. A few rows, the rest on "Show all".
class DeskAttendanceBlock extends StatefulWidget {
  const DeskAttendanceBlock({super.key, required this.attendance});

  final DayAttendance attendance;

  @override
  State<DeskAttendanceBlock> createState() => _DeskAttendanceBlockState();
}

class _DeskAttendanceBlockState extends State<DeskAttendanceBlock> {
  static const int _previewRows = 3;

  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final summary = widget.attendance.summary;
    final absent = widget.attendance.absent;

    if (summary.totalStudents == 0) {
      return EmptyState(
        message: l10n.deskAttendanceNoLessonsYet,
        icon: LucideIcons.calendarClock,
      );
    }

    final shown = _all ? absent : absent.take(_previewRows).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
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
        ),
        for (final student in shown) ...[
          const SizedBox(height: AppSpacing.s1h),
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
                ? () => context.push(AppRoutes.studentCard(student.studentId))
                : null,
          ),
        ],
        if (!_all && absent.length > _previewRows) ...[
          const SizedBox(height: AppSpacing.s2),
          AppButton(
            label: l10n.deskShowAllAbsent(absent.length),
            variant: AppButtonVariant.outline,
            size: AppButtonSize.medium,
            onPressed: () => setState(() => _all = true),
          ),
        ],
      ],
    );
  }
}
