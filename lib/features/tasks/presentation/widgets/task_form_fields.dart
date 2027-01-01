import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/task_category.dart';
import 'package:nizom_crm_mobile/core/enums/task_category_label.dart';
import 'package:nizom_crm_mobile/core/enums/task_priority.dart';
import 'package:nizom_crm_mobile/core/enums/task_priority_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/staff_task.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_assignee.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/task_actions.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/task_form_draft.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_switch.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_time_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// The fields of a task: the title, what to do and what to get, the category, the importance, who
/// does it and by when, and whether somebody checks it. A new task and an edit share the form; on
/// an edit a changed assignee is its own request after the save.
class TaskFormFields extends ConsumerStatefulWidget {
  const TaskFormFields({super.key, this.task, required this.assignees});

  final StaffTask? task;
  final List<TaskAssignee> assignees;

  @override
  ConsumerState<TaskFormFields> createState() => _TaskFormFieldsState();
}

class _TaskFormFieldsState extends ConsumerState<TaskFormFields>
    with SheetSubmit<TaskFormFields> {
  static const _titleMax = 200;
  static const _textMax = 2000;

  final _formKey = GlobalKey<FormState>();
  late final _draft = TaskFormDraft(widget.task);
  bool _tried = false;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _tried = true);
    final due = _draft.due;
    if (!validateForm(_formKey) || _draft.assigneeId == null || due == null) {
      return;
    }
    final form = _draft.toForm(due);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(taskActionsProvider);
    final task = widget.task;
    final assigneeId = _draft.assigneeId!;
    await submitAndClose(() async {
      if (task == null) {
        await actions.create(form);
        messenger.showSuccess(l10n.tasksCreated);
        return;
      }
      await actions.update(task.id, form);
      if (assigneeId != task.assigneeId) {
        await actions.assign(task.id, assigneeId);
      }
      messenger.showSuccess(l10n.tasksSaved);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final error = submitError;
    final theme = Theme.of(context);
    const gap = SizedBox(height: AppSpacing.s3);
    final assignees = widget.assignees;
    final task = widget.task;
    final currentAssigneeId = _draft.assigneeId;
    final hasCurrent =
        currentAssigneeId != null &&
        assignees.any((person) => person.id == currentAssigneeId);
    final assigneeOptions = [
      if (currentAssigneeId != null &&
          !hasCurrent &&
          task?.assigneeName != null)
        AppSelectOption(value: currentAssigneeId, label: task!.assigneeName!),
      for (final person in assignees)
        AppSelectOption(value: person.id, label: person.fullName),
    ];

    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => _draft.values,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _draft.title,
              label: l10n.tasksFieldTitle,
              hint: l10n.tasksFieldTitleHint,
              enabled: enabled,
              textInputAction: TextInputAction.next,
              inputFormatters: [LengthLimitingTextInputFormatter(_titleMax)],
              onChanged: (_) => clearSubmitError(),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? l10n.tasksTitleMissing : null,
            ),
            gap,
            AppTextField(
              controller: _draft.description,
              label: l10n.tasksFieldDescription,
              hint: l10n.fieldOptional,
              enabled: enabled,
              minLines: 2,
              maxLines: 5,
              inputFormatters: [LengthLimitingTextInputFormatter(_textMax)],
              onChanged: (_) => clearSubmitError(),
            ),
            gap,
            AppTextField(
              controller: _draft.expected,
              label: l10n.tasksFieldExpected,
              hint: l10n.fieldOptional,
              enabled: enabled,
              minLines: 2,
              maxLines: 4,
              inputFormatters: [LengthLimitingTextInputFormatter(_textMax)],
              onChanged: (_) => clearSubmitError(),
            ),
            gap,
            AppSelect<int>(
              label: l10n.tasksFieldAssignee,
              labelAbove: true,
              hint: assigneeOptions.isEmpty ? l10n.tasksAssigneeNone : null,
              options: assigneeOptions,
              value: _draft.assigneeId,
              enabled: enabled && assigneeOptions.isNotEmpty,
              errorText: _tried && _draft.assigneeId == null
                  ? l10n.tasksAssigneeMissing
                  : null,
              onChanged: (id) {
                setState(() => _draft.assigneeId = id);
                clearSubmitError();
              },
            ),
            gap,
            AppSelect<TaskCategory>(
              label: l10n.tasksFieldCategory,
              labelAbove: true,
              options: [
                for (final category in TaskCategory.values)
                  AppSelectOption(value: category, label: category.label(l10n)),
              ],
              value: _draft.category,
              enabled: enabled,
              onChanged: (category) {
                if (category != null) {
                  setState(() => _draft.category = category);
                  clearSubmitError();
                }
              },
            ),
            gap,
            AppChoiceChips<TaskPriority>(
              label: l10n.tasksFieldPriority,
              options: [
                for (final priority in TaskPriority.values)
                  AppSelectOption(value: priority, label: priority.label(l10n)),
              ],
              value: _draft.priority,
              enabled: enabled,
              onChanged: (priority) {
                setState(() => _draft.priority = priority);
                clearSubmitError();
              },
            ),
            gap,
            AppDatePickerField(
              label: l10n.tasksFieldDueDate,
              value: _draft.day,
              // A new task cannot start overdue; an old one keeps the day it has.
              minDate: widget.task == null ? parseDate(dushanbeToday()) : null,
              enabled: enabled,
              errorText: _tried && _draft.day == null
                  ? l10n.tasksDueMissing
                  : null,
              onChanged: (day) {
                setState(() => _draft.day = day);
                clearSubmitError();
              },
            ),
            gap,
            AppTimePickerField(
              label: l10n.tasksFieldDueTime,
              value: _draft.time,
              initialTime: TaskFormDraft.defaultDue,
              enabled: enabled,
              onChanged: (time) {
                setState(() => _draft.time = time);
                clearSubmitError();
              },
            ),
            gap,
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.tasksApprovalRequired,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                AppSwitch(
                  value: _draft.approval,
                  onChanged: enabled
                      ? (value) {
                          setState(() => _draft.approval = value);
                          clearSubmitError();
                        }
                      : null,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s1),
            Text(
              l10n.tasksApprovalHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (error != null) ...[
              gap,
              AppErrorPlate(
                message: formReasonMessage(
                  l10n,
                  error,
                  fallback: l10n.tasksSaveError,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: widget.task == null
                  ? l10n.tasksCreateSubmit
                  : l10n.tasksSaveSubmit,
              loading: submitting,
              locked: isReadOnly,
              onPressed: submitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
