import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/groups/domain/student_card_access.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_course_card.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_detail_skeleton.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_header.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_members_tabs.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_rating_table.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_status_badge.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_group_lessons.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// The group (DESIGN.md, "Группа"): the back tile and the status badge on top; the name with
/// "course · room · students"; the course card (progress, upcoming lessons, the journal button);
/// the folder tabs "Students / Rating / Left". Opened inside the shell, under the bottom bar.
///
/// A student sees the group as a member ([seesGroupAsMember]): instead of the tabs, "My lessons"
/// (their own marks and homework) and the rating by points.
class GroupDetailScreen extends ConsumerWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final int groupId;

  /// Pull to refresh: the group, its students and the journal numbers the tables use.
  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(groupStudentsProvider(groupId));
    ref.invalidate(groupLeftStudentsProvider(groupId));
    ref.invalidate(journalLessonsProvider);
    ref.invalidate(journalGridProvider);
    ref.invalidate(journalMonthsProvider(groupId));
    ref.invalidate(studentGroupLessonsProvider(groupId));
    final _ = await ref.refresh(groupDetailProvider(groupId).future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = ref.watch(groupDetailProvider(groupId));
    final status = group.value?.status;
    final member = seesGroupAsMember(ref.watch(currentRoleProvider));
    final l10n = context.l10n;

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
          loading: const GroupDetailSkeleton(),
          data: (data) => ListView(
            padding: context.screenPadding,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              GroupHeader(group: data),
              const SizedBox(height: AppSpacing.s4),
              GroupCourseCard(group: data),
              const SizedBox(height: AppSpacing.s4),
              if (member) ...[
                SectionDivider(label: l10n.groupMyLessons),
                const SizedBox(height: AppSpacing.s2),
                StudentGroupLessons(groupId: data.id),
                const SizedBox(height: AppSpacing.s4),
                SectionDivider(label: l10n.groupTabRating),
                const SizedBox(height: AppSpacing.s2),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: GroupRatingTable(groupId: data.id),
                ),
              ] else
                GroupMembersTabs(groupId: data.id),
            ],
          ),
        ),
      ),
    );
  }
}
