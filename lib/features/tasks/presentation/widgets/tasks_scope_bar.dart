import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_scope.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/task_access.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';

/// "All / Mine / To review / Overdue" above the list of tasks. A mentor or a user gets only "All"
/// and "Overdue": the server gives them their own tasks anyway, so "Mine" and "To review" say
/// nothing to them.
class TasksScopeBar extends ConsumerWidget {
  const TasksScopeBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reviewer = isTaskReviewer(ref.watch(currentRoleProvider));
    return AppSegmented<TaskScope>(
      segments: [
        AppSegment(value: TaskScope.all, label: l10n.tasksScopeAll),
        if (reviewer) ...[
          AppSegment(value: TaskScope.mine, label: l10n.tasksScopeMine),
          AppSegment(value: TaskScope.review, label: l10n.tasksScopeReview),
        ],
        AppSegment(value: TaskScope.overdue, label: l10n.tasksScopeOverdue),
      ],
      selected: ref.watch(taskScopeProvider),
      onChanged: ref.read(taskScopeProvider.notifier).set,
    );
  }
}
