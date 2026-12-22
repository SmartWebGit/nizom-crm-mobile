import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/task_category.dart';
import 'package:nizom_crm_mobile/core/enums/task_priority.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/staff_task.dart';
import 'package:nizom_crm_mobile/features/tasks/domain/task_form.dart';

/// What the task form holds while it is filled: the text boxes and the picked values. The form
/// owns it and disposes of it.
class TaskFormDraft {
  TaskFormDraft(StaffTask? task)
    : title = TextEditingController(text: task?.title),
      description = TextEditingController(text: task?.description),
      expected = TextEditingController(text: task?.expectedResult),
      category = task?.category ?? TaskCategory.other,
      priority = task?.priority ?? TaskPriority.medium,
      approval = task?.approvalRequired ?? true,
      assigneeId = task?.assigneeId,
      day = _dayOf(task?.dueDate),
      time = _timeOf(task?.dueDate);

  /// The hour a task is due when none was picked.
  static const defaultDue = TimeOfDay(hour: 18, minute: 0);

  final TextEditingController title;
  final TextEditingController description;
  final TextEditingController expected;
  TaskCategory category;
  TaskPriority priority;
  bool approval;
  int? assigneeId;
  DateTime? day;
  TimeOfDay? time;

  static DateTime? _dayOf(DateTime? due) =>
      due == null ? null : DateTime(due.year, due.month, due.day);

  static TimeOfDay? _timeOf(DateTime? due) =>
      due == null ? null : TimeOfDay(hour: due.hour, minute: due.minute);

  /// The picked day and hour; `null` without a day.
  DateTime? get due {
    final day = this.day;
    if (day == null) return null;
    final time = this.time ?? defaultDue;
    return DateTime(day.year, day.month, day.day, time.hour, time.minute);
  }

  /// Everything the person can change, to compare with what the form was opened with.
  List<Object?> get values => [
    title.text,
    description.text,
    expected.text,
    category,
    priority,
    approval,
    assigneeId,
    day,
    time,
  ];

  TaskForm toForm(DateTime due) => TaskForm(
    title: title.text.trim(),
    description: description.text.trim(),
    expectedResult: expected.text.trim(),
    category: category,
    priority: priority,
    dueDate: due,
    approvalRequired: approval,
    assigneeId: assigneeId,
  );

  void dispose() {
    title.dispose();
    description.dispose();
    expected.dispose();
  }
}
