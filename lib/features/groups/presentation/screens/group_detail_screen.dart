import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_course_card.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_header.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_members_tabs.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_status_badge.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The group (DESIGN.md, "Группа"): the back tile and the status badge on top; the name with
/// "course · room · students"; the course card (progress, upcoming lessons, the journal button);
/// the folder tabs "Students / Rating / Left". Opened inside the shell, under the bottom bar.
class GroupDetailScreen extends ConsumerWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final int groupId;

  /// Pull to refresh: the group, its students and the journal numbers the tables use.
  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(groupStudentsProvider(groupId));
    ref.invalidate(groupLeftStudentsProvider(groupId));
    ref.invalidate(journalLessonsProvider);
    ref.invalidate(journalGridProvider);
    final _ = await ref.refresh(groupDetailProvider(groupId).future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = ref.watch(groupDetailProvider(groupId));
    final status = group.valueOrNull?.status;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        actions: [
          if (status != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: Center(child: GroupStatusBadge(status: status)),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: AsyncValueView(
          value: group,
          onRetry: () => ref.invalidate(groupDetailProvider(groupId)),
          loading: const _DetailSkeleton(),
          data: (data) => ListView(
            padding: context.screenPadding,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              GroupHeader(group: data),
              const SizedBox(height: AppSpacing.s4),
              GroupCourseCard(group: data),
              const SizedBox(height: AppSpacing.s4),
              GroupMembersTabs(groupId: data.id),
            ],
          ),
        ),
      ),
    );
  }
}

/// The shape of the screen while the group loads: the title lines, the course card, the tabs.
class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: context.screenPadding,
      children: const [
        SkeletonBox(width: 220, height: 30),
        SizedBox(height: AppSpacing.s2),
        SkeletonBox(width: 260, height: 16),
        SizedBox(height: AppSpacing.s4),
        SkeletonBox(height: 220, radius: AppRadius.lg),
        SizedBox(height: AppSpacing.s4),
        SkeletonBox(height: 200, radius: AppRadius.lg),
      ],
    );
  }
}
