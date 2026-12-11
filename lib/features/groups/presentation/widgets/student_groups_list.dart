import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/student_card_access.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/my_groups_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_card.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A student's groups (DESIGN.md, "Экраны студента"): every group they study in now, course groups
/// and cluster subjects together (`GET /api/Group/my`; `/Group/paginated` has no cluster subjects),
/// going ones first, then those not started yet, finished ones last. No tabs and no search: a
/// student has two or three groups.
class StudentGroupsList extends ConsumerWidget {
  const StudentGroupsList({super.key, this.placeholder});

  /// A made-up card for the first-load skeleton.
  final Group? placeholder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(myGroupsProvider);

    return PagedListView<Group>(
      value: groups.whenData(
        (list) => PagedState(
          items: memberGroupsOrder(list),
          pageNumber: 1,
          totalPages: 1,
          totalRecords: list.length,
        ),
      ),
      separatorHeight: AppSpacing.s1h,
      emptyMessage: context.l10n.studentGroupsEmpty,
      placeholder: placeholder,
      onRefresh: () => ref.refresh(myGroupsProvider.future),
      // The whole list comes at once.
      onLoadMore: () {},
      itemBuilder: (context, group) => GroupCard(
        group: group,
        member: true,
        onTap: () => context.push('${AppRoutes.groups}/${group.id}'),
      ),
    );
  }
}
