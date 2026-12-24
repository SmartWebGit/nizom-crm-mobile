import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_stat_tile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_stat_tiles.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The student's numbers under the card; the groups open the groups tab. When the numbers do not
/// load the block is not drawn.
class ProfileStudentStats extends ConsumerWidget {
  const ProfileStudentStats({super.key, required this.studentId});

  final int studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final summaryValue = ref.watch(studentStudySummaryProvider(studentId));
    final summary = summaryValue.value;
    if (summary == null && summaryValue.hasError) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s3),
      child: summary == null
          ? const SkeletonBox(height: ProfileStatTile.skeletonHeight)
          : StudentStatTiles(
              summary: summary,
              attendanceHint: l10n.profileStatAttendanceHint,
              gradeHint: l10n.profileStatGradeHint,
              onGroups: () => context.go(AppRoutes.groups),
            ),
    );
  }
}
