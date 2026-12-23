import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_lesson.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_lesson_row.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Who taught": the lessons of a subgroup up to today with the mentor of each, the latest first.
/// The name stays after the team changed (the web's `LessonHistoryList`).
class SubgroupLessonsSheet extends ConsumerWidget {
  const SubgroupLessonsSheet({
    super.key,
    required this.cohortId,
    required this.subgroupId,
  });

  final int cohortId;
  final int subgroupId;

  static Future<void> show(
    BuildContext context, {
    required int cohortId,
    required int subgroupId,
  }) => showAppSheet<void>(
    context,
    builder: (_) =>
        SubgroupLessonsSheet(cohortId: cohortId, subgroupId: subgroupId),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = subgroupLessonsProvider((cohortId, subgroupId));
    return AppSheetFrame(
      title: l10n.clustersWhoTaught,
      subtitle: l10n.clustersWhoTaughtHint,
      child: AsyncBlock<PagedState<SubgroupLesson>>(
        value: ref.watch(provider),
        onRetry: () => ref.invalidate(provider),
        isEmpty: (page) => page.items.isEmpty,
        emptyMessage: l10n.clustersWhoTaughtEmpty,
        loading: const SkeletonTileList(avatar: false),
        data: (page) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final lesson in page.items) ...[
              SubgroupLessonRow(lesson: lesson),
              const SizedBox(height: AppSpacing.s1h),
            ],
            if (page.loadMoreError != null) ...[
              Text(l10n.clustersWhoTaughtError),
              const SizedBox(height: AppSpacing.s2),
            ],
            if (page.hasNextPage)
              AppButton(
                // After a failed page the same key tries it again.
                label: page.loadMoreError != null
                    ? l10n.retry
                    : l10n.auditHistoryMore,
                variant: AppButtonVariant.outline,
                loading: page.isLoadingMore,
                onPressed: () => ref.read(provider.notifier).loadMore(),
              ),
          ],
        ),
      ),
    );
  }
}
