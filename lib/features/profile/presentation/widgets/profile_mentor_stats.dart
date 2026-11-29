import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The mentor's three numbers under the card: active groups, students, lessons passed. The server
/// counts students and lessons with the finished groups. There is no rating (`averageRating` is
/// always null). When the numbers do not load the block is not drawn.
class ProfileMentorStats extends ConsumerWidget {
  const ProfileMentorStats({super.key});

  static const double _skeletonHeight = 72;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dashboard = ref.watch(mentorDashboardProvider);
    final stats = dashboard.valueOrNull?.stats;
    if (stats == null && dashboard.hasError) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s2),
      child: stats == null
          ? const SkeletonBox(height: _skeletonHeight, radius: AppRadius.md)
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Number(
                    icon: Icons.groups_rounded,
                    value: stats.activeGroups,
                    label: l10n.profileStatGroups(stats.activeGroups),
                  ),
                  const SizedBox(width: AppSpacing.s1h),
                  _Number(
                    icon: Icons.school_rounded,
                    value: stats.totalStudents,
                    label: l10n.profileStatStudents(stats.totalStudents),
                  ),
                  const SizedBox(width: AppSpacing.s1h),
                  _Number(
                    icon: Icons.event_available_rounded,
                    value: stats.completedLessons,
                    label: l10n.profileStatLessons(stats.completedLessons),
                  ),
                ],
              ),
            ),
    );
  }
}

/// An icon and a big number over its word.
class _Number extends StatelessWidget {
  const _Number({required this.icon, required this.value, required this.label});

  final IconData icon;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: AppTile.custom(
        // As tall as its neighbours, the number always on top.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: context.appColors.primaryText),
                  const SizedBox(width: AppSpacing.s1h),
                  Text('$value', style: theme.textTheme.titleMedium),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s1 / 2),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
