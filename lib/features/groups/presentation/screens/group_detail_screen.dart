import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_header.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_mentor_panel.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_period_card.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_progress_panel.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_schedule_panel.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_students_panel.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Reference detail screen: header, a 2x2 grid of panels, extra cards. Opened above the tab bar.
class GroupDetailScreen extends ConsumerWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = ref.watch(groupDetailProvider(groupId));

    return Scaffold(
      appBar: AppBar(title: Text(group.valueOrNull?.name ?? '')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(groupDetailProvider(groupId).future),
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
              AppButton(
                label: context.l10n.journalTitle,
                icon: Icons.menu_book_outlined,
                variant: AppButtonVariant.outline,
                onPressed: () => context.push(AppRoutes.groupJournal(groupId)),
              ),
              const SizedBox(height: AppSpacing.s4),
              _PanelRow(
                left: GroupProgressPanel(group: data),
                right: GroupSchedulePanel(group: data),
              ),
              const SizedBox(height: AppSpacing.s3),
              _PanelRow(
                left: GroupStudentsPanel(group: data),
                right: GroupMentorPanel(group: data),
              ),
              const SizedBox(height: AppSpacing.s3),
              GroupPeriodCard(group: data),
            ],
          ),
        ),
      ),
    );
  }
}

/// Two panels side by side, equal height (stays correct with large system fonts).
class _PanelRow extends StatelessWidget {
  const _PanelRow({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: AppSpacing.s3),
          Expanded(child: right),
        ],
      ),
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: context.screenPadding,
      children: const [
        SkeletonBox(height: 180, radius: AppRadius.lg),
        SizedBox(height: AppSpacing.s4),
        SkeletonBox(width: 200, height: 24),
        SizedBox(height: AppSpacing.s4),
        Row(
          children: [
            Expanded(child: SkeletonBox(height: 110, radius: AppRadius.lg)),
            SizedBox(width: AppSpacing.s3),
            Expanded(child: SkeletonBox(height: 110, radius: AppRadius.lg)),
          ],
        ),
      ],
    );
  }
}
