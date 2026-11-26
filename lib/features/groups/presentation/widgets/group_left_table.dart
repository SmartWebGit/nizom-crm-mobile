import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';

import 'group_member_row.dart';
import 'group_table_header.dart';
import 'group_table_skeleton.dart';

/// The "Left" tab of the group: who left, when, and why (the reason only for those who may see it;
/// the server leaves it out for the rest).
class GroupLeftTable extends ConsumerWidget {
  const GroupLeftTable({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final left = ref.watch(groupLeftStudentsProvider(groupId));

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
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.s3),
            child: BlockEmptyCard(
              message: l10n.groupNoLeftStudents,
              icon: Icons.person_off_outlined,
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GroupTableHeader(
              first: l10n.groupColStudent,
              columns: [l10n.groupColLeftOn],
            ),
            for (final (index, student) in list.indexed) ...[
              if (index > 0) const Divider(height: 1),
              GroupMemberRow(
                id: student.studentId,
                name: student.fullName,
                imageUrl: student.imageUrl,
                caption: student.leftReason,
                columns: [
                  Text(
                    student.leftDate == null
                        ? '—'
                        : formatDayMonthShort(l10n, student.leftDate!),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
