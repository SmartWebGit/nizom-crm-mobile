import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';
import 'package:nizom_crm_mobile/features/groups/domain/student_card_access.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_student_menu.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_student_skeleton.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/student_card_comments.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/student_card_groups.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/student_card_month.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/student_card_status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// One student of a group (DESIGN.md, "Карточка ученика"): who, the status and since when, the
/// month's numbers and the history of its lessons, the student's groups and the comments. The
/// branch's staff move the student, set the discount or let them go from the "⋯". Data: the
/// group's members and the journal's month table, then `Student/{id}`, its `groups-overview` and
/// the journal comments, each a block of its own.
class GroupStudentScreen extends ConsumerWidget {
  const GroupStudentScreen({
    super.key,
    required this.groupId,
    required this.studentId,
  });

  final int groupId;
  final int studentId;

  static const double _avatarRadius = 28;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final allowed = canOpenStudentCard(ref.watch(currentRoleProvider));
    final group = ref.watch(groupDetailProvider(groupId)).value;
    final student = ref
        .watch(groupStudentsProvider(groupId))
        .value
        ?.where((one) => one.studentId == studentId)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(group?.name ?? ''),
        actions: [
          if (allowed &&
              student != null &&
              group != null &&
              !group.isCluster &&
              canChangeGroupMembers(ref))
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: GroupStudentMoreButton(groupId: groupId, student: student),
            ),
        ],
      ),
      body: !allowed
          ? Center(child: EmptyState(message: l10n.studentCardNotFound))
          : ref
                .watch(groupStudentsProvider(groupId))
                .when(
                  skipLoadingOnReload: true,
                  loading: () => const GroupStudentSkeleton(),
                  error: (error, _) => Padding(
                    padding: const EdgeInsets.all(AppSpacing.screenH),
                    child: BlockErrorCard(
                      message: errorMessage(l10n, error),
                      onRetry: () =>
                          ref.invalidate(groupStudentsProvider(groupId)),
                    ),
                  ),
                  data: (students) {
                    for (final student in students) {
                      if (student.studentId == studentId) {
                        return _body(context, student);
                      }
                    }
                    return Center(
                      child: EmptyState(message: l10n.studentCardNotFound),
                    );
                  },
                ),
    );
  }

  Widget _body(BuildContext context, GroupStudent student) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final joined = student.joinDate;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenH,
        AppSpacing.s2,
        AppSpacing.screenH,
        AppSpacing.s5,
      ),
      children: [
        Row(
          children: [
            UserAvatar(
              name: student.fullName,
              imageUrl: student.imageUrl,
              id: student.studentId,
              radius: _avatarRadius,
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(student.fullName, style: theme.textTheme.titleLarge),
                  StudentCardStatusBadge(studentId: student.studentId),
                  if (joined != null)
                    Text(
                      l10n.groupInGroupSince(formatDate(joined)),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        StudentCardMonth(groupId: groupId, studentId: student.studentId),
        StudentCardGroups(studentId: student.studentId),
        StudentCardComments(studentId: student.studentId),
      ],
    );
  }
}
