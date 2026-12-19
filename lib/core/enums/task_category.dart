/// What a staff task is about; values match the backend's `TaskCategory` (`api/tasks.md`).
enum TaskCategory {
  finance(1),
  sales(2),
  journal(3),
  teachers(4),
  documentation(5),
  marketing(6),
  technical(7),
  operations(8),
  other(99);

  const TaskCategory(this.value);

  final int value;

  /// An unknown or missing value reads as "other".
  static TaskCategory fromValue(Object? value) {
    for (final category in values) {
      if (category.value == value) return category;
    }
    return other;
  }
}
