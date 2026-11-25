import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_list_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_card.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/groups_filters_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// Reference list screen: title, filters, endless list. Copy this shape for the other modules.
class GroupsScreen extends ConsumerWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final groups = ref.watch(groupsListProvider);
    final isMentor = ref.watch(currentRoleProvider) == Role.mentor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            AppSpacing.s4,
            AppSpacing.screenH,
            AppSpacing.s3,
          ),
          child: Text(
            l10n.navGroups,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const GroupsFiltersBar(),
        const SizedBox(height: AppSpacing.s3),
        Expanded(
          child: PagedListView(
            value: groups,
            emptyMessage: l10n.groupsEmpty,
            onRefresh: () => ref.refresh(groupsListProvider.future),
            onLoadMore: () => ref.read(groupsListProvider.notifier).loadMore(),
            itemBuilder: (context, group) => GroupCard(
              group: group,
              showMentor: !isMentor,
              onTap: () => context.push('${AppRoutes.groups}/${group.id}'),
            ),
          ),
        ),
      ],
    );
  }
}
