import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/mentor_stat_tiles.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_stat_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The mentor's three numbers under the card ([MentorStatTiles]). There is no rating (the server
/// dropped the field). When the numbers do not load the block is not drawn. Groups lead to the
/// groups tab, students to "My students".
class ProfileMentorStats extends ConsumerWidget {
  const ProfileMentorStats({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(mentorDashboardProvider);
    final stats = dashboard.value?.stats;
    if (stats == null && dashboard.hasError) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s3),
      child: stats == null
          ? const SkeletonBox(height: ProfileStatTile.skeletonHeight)
          : MentorStatTiles(
              stats: stats,
              lessonsHint: context.l10n.profileStatLessonsHint,
              onGroups: () => context.go(AppRoutes.groups),
              onStudents: () => context.push(AppRoutes.myStudents),
            ),
    );
  }
}
