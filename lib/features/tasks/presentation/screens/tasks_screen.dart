import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/task_category.dart';
import 'package:nizom_crm_mobile/core/enums/task_priority.dart';
import 'package:nizom_crm_mobile/core/enums/task_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/staff_task.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/task_access.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_form_sheet.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_row.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/tasks_scope_bar.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_list_screen.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
const _skeletonTask = StaffTask(
  id: 0,
  title: 'Check the cash desk for October',
  status: TaskStatus.inProgress,
  priority: TaskPriority.medium,
  category: TaskCategory.finance,
  approvalRequired: true,
  isOverdue: false,
  assigneeName: 'Madina Yusupova',
);

/// "Tasks" of the branch's staff (from "More"): the four views, a search by title and a row per
/// task; a row opens the card, "+" sets a new task (SuperAdmin, Admin, Manager).
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final page = ref.watch(tasksProvider);
    final total = page.shownTotal;
    final mayCreate = isTaskReviewer(ref.watch(currentRoleProvider));

    return AppListScreen(
      title: mayCreate ? l10n.tasksTitle : l10n.tasksMyTitle,
      subtitle: total == null ? null : l10n.tasksCount(total),
      onAdd: mayCreate ? () => TaskFormSheet.create(context) : null,
      addTooltip: l10n.tasksCreateTitle,
      filters: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
            child: TasksScopeBar(),
          ),
          const SizedBox(height: AppSpacing.s2),
          AppFilterBar(
            searchHint: l10n.tasksSearchHint,
            onSearch: ref.read(tasksSearchProvider.notifier).set,
          ),
        ],
      ),
      list: PagedListView<StaffTask>(
        value: page,
        padding: AppListScreen.listPadding,
        separatorHeight: AppSpacing.s1h,
        emptyMessage: l10n.tasksEmpty,
        placeholder: _skeletonTask,
        onRefresh: () => ref.refresh(tasksProvider.future),
        onLoadMore: () => ref.read(tasksProvider.notifier).loadMore(),
        itemKey: (item) => item.id,
        itemBuilder: (context, task) =>
            TaskRow(task: task, skeleton: identical(task, _skeletonTask)),
      ),
    );
  }
}
