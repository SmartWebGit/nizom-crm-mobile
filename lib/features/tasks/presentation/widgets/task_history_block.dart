import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/task_history_action.dart';
import 'package:nizom_crm_mobile/core/enums/task_history_action_label.dart';
import 'package:nizom_crm_mobile/core/enums/task_status.dart';
import 'package:nizom_crm_mobile/core/enums/task_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_history_item.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "History" of a task: who did what and when, newest events last as the server gives them.
class TaskHistoryBlock extends ConsumerWidget {
  const TaskHistoryBlock({super.key, required this.taskId});

  final int taskId;

  /// What one line says. A status change names both statuses in the person's language.
  static String describe(AppLocalizations l10n, TaskHistoryItem item) {
    if (item.action == TaskHistoryAction.statusChanged) {
      return l10n.tasksHistoryStatus(
        _statusText(l10n, item.oldValue),
        _statusText(l10n, item.newValue),
      );
    }
    return item.action.label(l10n);
  }

  static String _statusText(AppLocalizations l10n, String? name) =>
      TaskStatus.fromName(name)?.label(l10n) ?? '—';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.tasksHistory),
        const SizedBox(height: AppSpacing.s2),
        AsyncBlock<List<TaskHistoryItem>>(
          value: ref.watch(taskHistoryProvider(taskId)),
          onRetry: () => ref.invalidate(taskHistoryProvider(taskId)),
          isEmpty: (items) => items.isEmpty,
          emptyMessage: l10n.tasksHistoryEmpty,
          loading: const SkeletonTileList(avatar: false, itemCount: 2),
          data: (items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        describe(l10n, item),
                        style: theme.textTheme.bodyMedium,
                      ),
                      Text(
                        [
                          ?item.authorName,
                          formatDateTime(item.createdAt),
                        ].join(' · '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
