import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_scope.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/task_access.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_chip_key.dart';

/// "All / Mine / To review / Overdue" above the list of tasks as wrapping chips so
/// long labels ("На проверке", "Просроченные") never truncate on narrow screens or in Tajik.
class TasksScopeBar extends ConsumerWidget {
  const TasksScopeBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reviewer = isTaskReviewer(ref.watch(currentRoleProvider));
    final selected = ref.watch(taskScopeProvider);
    final setScope = ref.read(taskScopeProvider.notifier).set;
    final scopes = [
      (TaskScope.all, l10n.tasksScopeAll, LucideIcons.list),
      if (reviewer) ...[
        (TaskScope.mine, l10n.tasksScopeMine, LucideIcons.user),
        (TaskScope.review, l10n.tasksScopeReview, LucideIcons.eye),
      ],
      (TaskScope.overdue, l10n.tasksScopeOverdue, LucideIcons.clockAlert),
    ];
    return Wrap(
      spacing: AppSpacing.s1h,
      runSpacing: AppSpacing.s1h,
      children: [
        for (final (scope, label, icon) in scopes)
          FilterChipKey(
            label: label,
            icon: selected == scope ? LucideIcons.check : icon,
            active: selected == scope,
            semanticLabel: label,
            onTap: () => setScope(scope),
          ),
      ],
    );
  }
}
