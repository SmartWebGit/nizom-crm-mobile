import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_option.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/providers/course_options_provider.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/group_attendance.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/widgets/dashboard_day_header.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/widgets/day_attendance_counters.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/widgets/group_attendance_card.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Attendance of the day" (web `/dashboard/journal`): any past day, all courses or one; the day's
/// totals, then each group whose lesson started, with who did not come. Excel gives the journal's
/// marks of that day.
class DashboardJournalScreen extends ConsumerWidget {
  const DashboardJournalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final courses = ref.watch(courseOptionsProvider).value;
    final canExport = can(
      ref.watch(currentRoleProvider),
      AppAction.attendanceExport,
    );

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.dashboardJournalTitle),
      ),
      body: AppRefresh(
        onRefresh: () => ref.refresh(groupAttendanceProvider.future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.screenPadding,
          children: [
            DashboardDayHeader(day: journalDayProvider),
            const SizedBox(height: AppSpacing.s2),
            AppSelect<int>(
              label: l10n.dashboardCourse,
              options: [
                for (final course in courses ?? const <CourseOption>[])
                  AppSelectOption(value: course.id, label: course.name),
              ],
              value: ref.watch(attendanceCourseProvider),
              hint: l10n.reportsAny,
              clearLabel: l10n.reportsAny,
              enabled: courses != null,
              onChanged: ref.read(attendanceCourseProvider.notifier).set,
            ),
            if (canExport) ...[
              const SizedBox(height: AppSpacing.s2),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ExcelShareButton(
                  load: ref.read(dashboardActionsProvider).exportAttendance,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s3),
            AsyncBlock<DayGroupAttendance>(
              value: ref.watch(groupAttendanceProvider),
              onRetry: () => ref.invalidate(groupAttendanceProvider),
              isEmpty: (day) => day.groups.isEmpty,
              emptyMessage: l10n.dashboardNoLessonsThatDay,
              emptyIcon: LucideIcons.calendarClock,
              loading: const SkeletonTileList(),
              data: (day) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DayAttendanceCounters(summary: day.summary),
                  for (final group in day.groups) ...[
                    const SizedBox(height: AppSpacing.s3),
                    GroupAttendanceCard(group: group),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
