import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_row_mode_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_legend.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_table.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_month_controls.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_month_skeleton.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';

/// One month of the journal: loads it and shows loading (skeleton), a failure with "Retry", "no
/// lessons" (a month the server has none for is not an error), or the legend and the table.
///
/// A reload of the same month (after a cell was saved) keeps the table on screen; only another
/// month starts from the skeleton.
class JournalMonthGridBody extends ConsumerWidget {
  const JournalMonthGridBody({
    super.key,
    required this.groupId,
    required this.month,
  });

  final int groupId;
  final JournalMonth month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final key = (groupId: groupId, month: month);
    final grid = ref.watch(journalGridProvider(key));

    return grid.when(
      skipLoadingOnReload: true,
      loading: () => const JournalMonthSkeleton(),
      error: (error, _) {
        if (grid.isLoading) return const JournalMonthSkeleton();
        return ErrorState(
          message: errorMessage(l10n, error),
          onRetry: () => ref.invalidate(journalGridProvider(key)),
        );
      },
      data: (data) {
        if (data == null || data.isEmpty) {
          return EmptyState(
            message: l10n.journalNoLessons,
            icon: LucideIcons.calendarX,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            JournalMonthControls(groupId: groupId),
            const SizedBox(height: AppSpacing.s2),
            JournalGridLegend(
              layer: ref.watch(journalMonthLayerProvider(groupId)),
              hasExam: data.lessons.any(
                (lesson) => lesson.type == LessonType.exam,
              ),
            ),
            const SizedBox(height: AppSpacing.s2),
            JournalGridTable(
              key: ValueKey(month),
              groupId: groupId,
              month: key,
              grid: data,
            ),
          ],
        );
      },
    );
  }
}
