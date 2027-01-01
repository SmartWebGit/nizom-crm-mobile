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
import 'package:nizom_crm_mobile/features/groups/domain/student_card_access.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_member_row.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_student_menu.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_table_skeleton.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';

/// The "Left" tab of the group: who left, until when they were in it, and why (the reason only for
/// those who may see it; the server leaves it out for the rest).
class GroupLeftTable extends ConsumerWidget {
  const GroupLeftTable({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final left = ref.watch(groupLeftStudentsProvider(groupId));
    final manages = canChangeGroupMembers(ref);
    final opens = canOpenStudentCard(ref.watch(currentRoleProvider));

    return left.when(
      skipLoadingOnReload: true,
      loading: () => const GroupTableSkeleton(),
      error: (error, _) => Padding(
        padding: const EdgeInsets.all(AppSpacing.s3),
        child: BlockErrorCard(
          message: errorMessage(l10n, error),
          onRetry: () => ref.invalidate(groupLeftStudentsProvider(groupId)),
        ),
      ),
      data: (list) {
        if (list.isEmpty) {
          return EmptyState(
            message: l10n.groupNoLeftStudents,
            icon: LucideIcons.userX,
            framed: false,
          );
        }
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.s2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, student) in list.indexed) ...[
                if (index > 0) const SizedBox(height: AppSpacing.s1h),
                Builder(
                  // The menu hangs from the row itself.
                  builder: (rowContext) => GroupMemberRow(
                    onTap: manages
                        ? () => openLeftStudentMenu(
                            rowContext,
                            ref,
                            groupId: groupId,
                            student: student,
                          )
                        : opens
                        ? () => context.push(
                            AppRoutes.studentCard(student.studentId),
                          )
                        : null,
                    onLongPress: !manages
                        ? null
                        : () => openLeftStudentMenu(
                            rowContext,
                            ref,
                            groupId: groupId,
                            student: student,
                          ),
                    id: student.studentId,
                    name: student.fullName,
                    imageUrl: student.imageUrl,
                    trailing: manages
                        ? const Icon(LucideIcons.ellipsisVertical)
                        : null,
                    showChevron: !manages && opens,
                    caption: [
                      if (student.leftDate != null)
                        l10n.groupInGroupUntil(
                          formatDayMonthShort(l10n, student.leftDate!),
                        ),
                      ?student.leftReason,
                    ].join(' · '),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
