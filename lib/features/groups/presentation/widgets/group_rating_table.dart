import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_month_stats.dart';
import 'package:nizom_crm_mobile/features/groups/domain/student_card_access.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_attendance_text.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_member_row.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_rank_tile.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_table_header.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_table_skeleton.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// The "Rating" tab of the group: a month switch (the last months with lessons) and the students by
/// their points that month (grades and bonus points, as the journal sums them), the best first.
/// The same numbers as the web's leaderboard. A student sees only the places and the points, with
/// their own row selected: other students' attendance is not theirs to see.
class GroupRatingTable extends ConsumerStatefulWidget {
  const GroupRatingTable({super.key, required this.groupId});

  final int groupId;

  @override
  ConsumerState<GroupRatingTable> createState() => _GroupRatingTableState();
}

class _GroupRatingTableState extends ConsumerState<GroupRatingTable> {
  /// `AppSegmented` holds up to four.
  static const int _monthsShown = 4;

  JournalMonth? _picked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = JournalMonth.currentInDushanbe();
    final month = _picked ?? current;
    final key = (groupId: widget.groupId, month: month);
    final grid = ref.watch(journalGridProvider(key));
    final role = ref.watch(currentRoleProvider);
    final opens = canOpenStudentCard(role);
    final member = seesGroupAsMember(role);
    final selfId = member ? ref.watch(selfStudentIdProvider) : null;
    final all =
        ref.watch(journalMonthsProvider(widget.groupId)).value ??
        const <JournalMonth>[];
    final past = [
      for (final item in all)
        if (item.compareTo(current) <= 0) item,
    ];
    final months = past.length > _monthsShown
        ? past.sublist(past.length - _monthsShown)
        : past;

    String monthName(JournalMonth item) {
      final short = formatMonthShort(l10n, item.month);
      return '${short.substring(0, 1).toUpperCase()}${short.substring(1)}';
    }

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (months.length > 1) ...[
            AppSegmented<JournalMonth>(
              segments: [
                for (final item in months)
                  AppSegment(value: item, label: monthName(item)),
              ],
              selected: month,
              onChanged: (item) => setState(() => _picked = item),
            ),
            const SizedBox(height: AppSpacing.s3),
          ],
          grid.when(
            skipLoadingOnReload: true,
            loading: () => const GroupTableSkeleton(),
            error: (error, _) => BlockErrorCard(
              message: errorMessage(l10n, error),
              onRetry: () => ref.invalidate(journalGridProvider(key)),
            ),
            data: (data) => _ranking(
              context,
              data,
              opens: opens,
              member: member,
              selfId: selfId,
            ),
          ),
        ],
      ),
    );
  }

  Widget _ranking(
    BuildContext context,
    JournalMonthGrid? data, {
    required bool opens,
    required bool member,
    required int? selfId,
  }) {
    final l10n = context.l10n;
    final ranked = [
      for (final student in data?.students ?? const <JournalGridStudent>[])
        if (student.totalPoints > 0) student,
    ]..sort((a, b) => b.totalPoints.compareTo(a.totalPoints));
    if (data == null || ranked.isEmpty) {
      return EmptyState(
        message: l10n.groupRatingEmpty,
        icon: LucideIcons.trophy,
        framed: false,
      );
    }
    final stats = GroupStudentMonth.of(data);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupTableHeader(
          first: l10n.groupColPlace,
          columns: [if (!member) l10n.groupColAttendance, l10n.groupColPoints],
        ),
        for (final (index, student) in ranked.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.s1h),
          GroupMemberRow(
            onTap: !opens
                ? null
                : () => context.push(
                    AppRoutes.groupStudent(widget.groupId, student.studentId),
                  ),
            id: student.studentId,
            name: student.name,
            leading: GroupRankTile(index + 1),
            selected: selfId != null && student.studentId == selfId,
            caption: member
                ? null
                : (stats[student.studentId]?.absences ?? 0) == 0
                ? l10n.groupNoMisses
                : l10n.groupMissedCount(stats[student.studentId]!.absences),
            columns: [
              if (!member)
                GroupAttendanceText(
                  stats[student.studentId]?.attendancePercent,
                ),
              StatusBadge(label: formatScore(student.totalPoints)),
            ],
          ),
        ],
      ],
    );
  }
}
