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
import 'package:nizom_crm_mobile/shared/widgets/app_timeline.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "History" of a task: who did what, when and why, newest events last as the server gives them.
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
          data: (items) => AppTimeline(
            steps: [
              for (final item in items)
                (
                  title: describe(l10n, item),
                  meta: [
                    ?item.comment,
                    [
                      ?item.authorName,
                      formatDateTime(item.createdAt),
                    ].join(' · '),
                  ].join('\n'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
