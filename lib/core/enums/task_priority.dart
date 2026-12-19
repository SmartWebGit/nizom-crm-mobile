/// Importance of a staff task; values match the backend's `TaskPriority` (`api/tasks.md`, from 1).
enum TaskPriority {
  low(1),
  medium(2),
  high(3),
  critical(4);

  const TaskPriority(this.value);

  final int value;

  /// An unknown or missing value reads as medium, the backend's default.
  static TaskPriority fromValue(Object? value) {
    for (final priority in values) {
      if (priority.value == value) return priority;
    }
    return medium;
  }
}
