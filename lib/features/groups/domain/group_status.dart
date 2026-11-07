/// Status of a group; values match the backend's `GroupStatus` enum.
enum GroupStatus {
  active(0),
  inactive(1),
  completed(2);

  const GroupStatus(this.value);

  final int value;

  /// `null` for a value this app does not know, so a new backend status never crashes the screen.
  static GroupStatus? fromValue(Object? value) {
    for (final status in values) {
      if (status.value == value) return status;
    }
    return null;
  }
}
