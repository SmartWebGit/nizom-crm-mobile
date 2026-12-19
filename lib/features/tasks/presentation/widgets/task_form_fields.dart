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
import 'package:nizom_crm_mobile/features/tasks/domain/task_form.dart';
import 'package:nizom_crm_mobile/features/tasks/presentation/providers/task_actions.dart';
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
  static const _defaultDue = TimeOfDay(hour: 18, minute: 0);

  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.task?.title);
  late final _description = TextEditingController(
    text: widget.task?.description,
  );
  late final _expected = TextEditingController(
    text: widget.task?.expectedResult,
  );
  late var _category = widget.task?.category ?? TaskCategory.other;
  late var _priority = widget.task?.priority ?? TaskPriority.medium;
  late var _approval = widget.task?.approvalRequired ?? true;
  late int? _assigneeId = widget.task?.assigneeId;
  late DateTime? _day = _dayOf(widget.task?.dueDate);
  late TimeOfDay? _time = _timeOf(widget.task?.dueDate);
  bool _tried = false;

  static DateTime? _dayOf(DateTime? due) =>
      due == null ? null : DateTime(due.year, due.month, due.day);

  static TimeOfDay? _timeOf(DateTime? due) =>
      due == null ? null : TimeOfDay(hour: due.hour, minute: due.minute);

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _expected.dispose();
    super.dispose();
  }

  DateTime? get _due {
    final day = _day;
    if (day == null) return null;
    final time = _time ?? _defaultDue;
    return DateTime(day.year, day.month, day.day, time.hour, time.minute);
  }

  Future<void> _submit() async {
    setState(() => _tried = true);
    final due = _due;
    if (!validateForm(_formKey) || _assigneeId == null || due == null) return;
    final form = TaskForm(
      title: _title.text.trim(),
      description: _description.text.trim(),
      expectedResult: _expected.text.trim(),
      category: _category,
      priority: _priority,
      dueDate: due,
      approvalRequired: _approval,
      assigneeId: _assigneeId,
    );
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(taskActionsProvider);
    final task = widget.task;
    final assigneeId = _assigneeId!;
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

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _title,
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
            controller: _description,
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
            controller: _expected,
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
            hint: assignees.isEmpty ? l10n.tasksAssigneeNone : null,
            options: [
              for (final person in assignees)
                AppSelectOption(value: person.id, label: person.fullName),
            ],
            value: _assigneeId,
            enabled: enabled && assignees.isNotEmpty,
            errorText: _tried && _assigneeId == null
                ? l10n.tasksAssigneeMissing
                : null,
            onChanged: (id) {
              setState(() => _assigneeId = id);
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
            value: _category,
            enabled: enabled,
            onChanged: (category) {
              if (category != null) setState(() => _category = category);
            },
          ),
          gap,
          AppChoiceChips<TaskPriority>(
            label: l10n.tasksFieldPriority,
            options: [
              for (final priority in TaskPriority.values)
                AppSelectOption(value: priority, label: priority.label(l10n)),
            ],
            value: _priority,
            enabled: enabled,
            onChanged: (priority) => setState(() => _priority = priority),
          ),
          gap,
          AppDatePickerField(
            label: l10n.tasksFieldDueDate,
            value: _day,
            // A new task cannot start overdue; an old one keeps the day it has.
            minDate: widget.task == null ? parseDate(dushanbeToday()) : null,
            enabled: enabled,
            errorText: _tried && _day == null ? l10n.tasksDueMissing : null,
            onChanged: (day) {
              setState(() => _day = day);
              clearSubmitError();
            },
          ),
          gap,
          AppTimePickerField(
            label: l10n.tasksFieldDueTime,
            value: _time,
            initialTime: _defaultDue,
            enabled: enabled,
            onChanged: (time) => setState(() => _time = time),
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
                value: _approval,
                onChanged: enabled
                    ? (value) => setState(() => _approval = value)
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
    );
  }
}
