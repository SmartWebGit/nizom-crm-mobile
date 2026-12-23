/// Where a student stands in a group **now**, the backend's `StudentMembershipState`
/// (`nizom-docs/api/journal.md`, the month table). Anybody but [studying] is listed apart from the
/// class: only their marks of the month are left.
enum StudentMembership {
  studying(0),
  left(1),
  removed(2),

  /// Moved to another group (or switched off, which no screen does).
  transferred(3);

  const StudentMembership(this.value);

  final int value;

  /// An unknown or missing value is an ordinary student, as before the field existed.
  static StudentMembership fromValue(Object? value) {
    for (final state in values) {
      if (state.value == value) return state;
    }
    return studying;
  }
}
