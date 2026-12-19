/// What happened to a task, as the backend's `TaskHistoryActionType` numbers it (`api/tasks.md`).
enum TaskHistoryAction {
  created(1),
  updated(2),
  assigned(3),
  reassigned(4),
  statusChanged(5),
  commentAdded(6),
  attachmentAdded(7),
  cancelled(8),
  deleted(9),
  notificationSent(10),
  attachmentDeleted(11),
  commentUpdated(12),
  commentDeleted(13),
  other(0);

  const TaskHistoryAction(this.value);

  final int value;

  /// A number the app does not know reads as [other], shown as a plain "change".
  static TaskHistoryAction fromValue(Object? value) {
    for (final action in values) {
      if (action.value == value) return action;
    }
    return other;
  }
}
