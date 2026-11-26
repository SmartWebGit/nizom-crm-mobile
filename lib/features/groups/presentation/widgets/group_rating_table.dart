import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

import 'group_member_row.dart';
import 'group_table_header.dart';
import 'group_table_skeleton.dart';

/// The "Rating" tab of the group: the students by their points this month (grades and bonus
/// points, as the journal sums them), the best first. The same numbers as the web's leaderboard.
class GroupRatingTable extends ConsumerWidget {
  const GroupRatingTable({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final month = JournalMonth.currentInDushanbe();
    final key = (groupId: groupId, month: month);
    final grid = ref.watch(journalGridProvider(key));

    return grid.when(
      skipLoadingOnReload: true,
      loading: () => const GroupTableSkeleton(),
      error: (error, _) => Padding(
        padding: const EdgeInsets.all(AppSpacing.s3),
        child: BlockErrorCard(
          message: errorMessage(l10n, error),
          onRetry: () => ref.invalidate(journalGridProvider(key)),
        ),
      ),
      data: (data) {
        final ranked = [
          for (final student in data?.students ?? const [])
            if (student.totalPoints > 0) student,
        ]..sort((a, b) => b.totalPoints.compareTo(a.totalPoints));
        if (ranked.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.s3),
            child: BlockEmptyCard(
              message: l10n.groupRatingEmpty,
              icon: Icons.emoji_events_outlined,
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GroupTableHeader(
              first: l10n.groupRatingMonth(
                formatMonthYear(l10n, month.month, month.year),
              ),
              columns: [l10n.groupColPoints],
            ),
            for (final (index, student) in ranked.indexed) ...[
              if (index > 0) const Divider(height: 1),
              GroupMemberRow(
                id: student.studentId,
                name: student.name,
                leading: SizedBox(
                  width: AppSpacing.s5,
                  child: Text(
                    '${index + 1}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                columns: [
                  StatusBadge(
                    label: formatScore(student.totalPoints),
                    tone: index == 0 ? StatusTone.success : StatusTone.info,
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
