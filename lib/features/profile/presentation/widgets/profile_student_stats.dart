import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_stat_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_popover.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The student's numbers under the card, like the mentor's: active groups (blue, opens the groups
/// tab), attendance (green) and the average grade (amber); the last two say in a popover what is
/// counted. A number the student does not have yet (no lessons, no grades) is left out; when the
/// numbers do not load the block is not drawn.
class ProfileStudentStats extends ConsumerWidget {
  const ProfileStudentStats({super.key, required this.studentId});

  final int studentId;

  static const double _skeletonHeight = 132;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final summaryValue = ref.watch(studentStudySummaryProvider(studentId));
    final summary = summaryValue.value;
    if (summary == null && summaryValue.hasError) {
      return const SizedBox.shrink();
    }
    final grade = summary?.averageGrade;

    Widget hinted({
      required IconData icon,
      required Color face,
      required Color edge,
      required Color iconColor,
      required String value,
      required String label,
      required String hint,
    }) {
      // The builder's context is the tile: the popover points at it.
      return Builder(
        builder: (tile) => ProfileStatTile(
          icon: icon,
          face: face,
          edge: edge,
          iconColor: iconColor,
          value: value,
          label: label,
          onTap: () => showAppPopover<void>(
            tile,
            builder: (popover) =>
                Text(hint, style: Theme.of(popover).textTheme.bodyMedium),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s3),
      child: summary == null
          ? const SkeletonBox(height: _skeletonHeight)
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileStatTile(
                    icon: LucideIcons.users,
                    face: colors.primaryFill,
                    edge: colors.primaryEdge,
                    iconColor: colors.onSuccess,
                    value: '${summary.activeGroupsCount}',
                    label: l10n.profileStatGroups(summary.activeGroupsCount),
                    onTap: () => context.go(AppRoutes.groups),
                  ),
                  if (summary.totalLessons > 0) ...[
                    const SizedBox(width: AppSpacing.s2),
                    hinted(
                      icon: LucideIcons.listChecks,
                      face: colors.successFill,
                      edge: colors.successEdge,
                      iconColor: colors.onSuccess,
                      value: '${summary.attendanceRatePercent.round()}%',
                      label: l10n.studentAttendance,
                      hint: l10n.profileStatAttendanceHint,
                    ),
                  ],
                  if (grade != null) ...[
                    const SizedBox(width: AppSpacing.s2),
                    hinted(
                      icon: LucideIcons.star,
                      face: colors.warningFill,
                      edge: colors.warningEdge,
                      iconColor: colors.onWarning,
                      value: '${grade.round()}',
                      label: l10n.studentAverageGrade,
                      hint: l10n.profileStatGradeHint,
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
