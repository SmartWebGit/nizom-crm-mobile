/// Status of a staff task; values match the backend's `TaskStatus` (`api/tasks.md`, numbers from 1).
enum TaskStatus {
  newTask(1),
  inProgress(2),
  submitted(3),
  returned(4),
  completed(5),
  cancelled(6);

  const TaskStatus(this.value);

  final int value;

  /// An unknown or missing value reads as a new task.
  static TaskStatus fromValue(Object? value) {
    for (final status in values) {
      if (status.value == value) return status;
    }
    return newTask;
  }

  /// The history writes a status change as the status's name (`"Submitted"`), not a number.
  static TaskStatus? fromName(String? name) {
    for (final status in values) {
      if (status.apiName == name) return status;
    }
    return null;
  }

  /// The name the backend uses for this status in text (history).
  String get apiName => switch (this) {
    newTask => 'New',
    inProgress => 'InProgress',
    submitted => 'Submitted',
    returned => 'Returned',
    completed => 'Completed',
    cancelled => 'Cancelled',
  };

  /// Completed and cancelled tasks are closed: no edit, no new assignee, no cancel.
  bool get isClosed => this == completed || this == cancelled;
}
