import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/staff_task.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/tasks_providers.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/widgets/task_form_fields.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// "New task" and "Edit task". The sheet first loads who the task can be given to, then shows the
/// form.
class TaskFormSheet extends ConsumerWidget {
  const TaskFormSheet({super.key, this.task});

  /// The task to edit; `null` for a new one.
  final StaffTask? task;

  static Future<void> create(BuildContext context) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => const TaskFormSheet(),
  );

  static Future<void> edit(BuildContext context, StaffTask task) =>
      showAppSheet<bool>(
        context,
        guarded: true,
        builder: (_) => TaskFormSheet(task: task),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = task;
    return AppSheetFrame(
      title: current == null ? l10n.tasksCreateTitle : l10n.tasksEditTitle,
      subtitle: current?.title,
      child: AsyncValueView(
        value: ref.watch(taskAssigneesProvider),
        onRetry: () => ref.invalidate(taskAssigneesProvider),
        loading: const SkeletonBox(height: 240),
        data: (assignees) =>
            TaskFormFields(task: current, assignees: assignees),
      ),
    );
  }
}
