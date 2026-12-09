import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_groups_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// "Группы" of the student card: the groups the student is in (for a mentor, only his own, as
/// `GET /api/Student/{id}/groups-overview` answers him). A secondary block: empty or refused, it
/// is not drawn.
class StudentCardGroups extends ConsumerWidget {
  const StudentCardGroups({super.key, required this.studentId});

  final int studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncBlock(
      value: ref.watch(studentGroupsOverviewProvider(studentId)),
      loading: const Padding(
        padding: EdgeInsets.only(top: AppSpacing.s4),
        child: SkeletonTileList(itemCount: 2, avatar: false),
      ),
      isSecondary: true,
      isEmpty: (groups) => groups.isEmpty,
      onRetry: () => ref.invalidate(studentGroupsOverviewProvider(studentId)),
      data: (groups) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s4),
        child: StudentGroupsCard(
          groups: groups,
          title: context.l10n.studentCardGroupsTitle,
        ),
      ),
    );
  }
}
