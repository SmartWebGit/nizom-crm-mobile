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

/// The mentor's three numbers under the card: active groups, students, lessons passed, in the three
/// colors of the counters on Today. The server counts students and lessons with the finished groups.
/// There is no rating (`averageRating` is always null). When the numbers do not load the block is
/// not drawn. Groups lead to the groups tab, students to "My students"; lessons have no list in the
/// API, so their tile says in a popover what is counted.
class ProfileMentorStats extends ConsumerWidget {
  const ProfileMentorStats({super.key});

  static const double _skeletonHeight = 132;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final dashboard = ref.watch(mentorDashboardProvider);
    final stats = dashboard.value?.stats;
    if (stats == null && dashboard.hasError) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s3),
      child: stats == null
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
                    value: '${stats.activeGroups}',
                    label: l10n.profileStatGroups(stats.activeGroups),
                    onTap: () => context.go(AppRoutes.groups),
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  ProfileStatTile(
                    icon: LucideIcons.graduationCap,
                    face: colors.successFill,
                    edge: colors.successEdge,
                    iconColor: colors.onSuccess,
                    value: '${stats.totalStudents}',
                    label: l10n.profileStatStudents(stats.totalStudents),
                    onTap: () => context.push(AppRoutes.myStudents),
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  // The builder's context is the tile: the popover points at it.
                  Builder(
                    builder: (tile) => ProfileStatTile(
                      icon: LucideIcons.calendarCheck,
                      face: colors.warningFill,
                      edge: colors.warningEdge,
                      iconColor: colors.onWarning,
                      value: '${stats.completedLessons}',
                      label: l10n.profileStatLessons(stats.completedLessons),
                      onTap: () => showAppPopover<void>(
                        tile,
                        builder: (popover) => Text(
                          l10n.profileStatLessonsHint,
                          style: Theme.of(popover).textTheme.bodyMedium,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
