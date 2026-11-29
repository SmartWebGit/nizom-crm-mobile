/// Kind of a mentor's comment on a student; values match the backend's `CommentCategory`
/// (`nizom-docs/api/journal.md`).
enum CommentCategory {
  general(0),
  positive(1),
  warning(2),
  behavior(3),
  homework(4),
  participation(5);

  const CommentCategory(this.value);

  final int value;

  /// `null` for a missing or unknown value.
  static CommentCategory? fromValue(Object? value) {
    for (final category in values) {
      if (category.value == value) return category;
    }
    return null;
  }
}
