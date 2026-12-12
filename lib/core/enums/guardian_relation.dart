/// Who a guardian is to the student (`GuardianRelation`, `nizom-docs/api/students.md` §3). It comes
/// as a name (`Mother`) and goes back as a number `0..8` in this order.
enum GuardianRelation {
  father,
  mother,
  grandfather,
  grandmother,
  brother,
  sister,
  uncle,
  aunt,
  other;

  /// The number the create and edit forms send.
  int get apiValue => index;

  /// From the backend's name, any case; anything unknown is [other].
  static GuardianRelation fromName(String? name) {
    final key = name?.trim().toLowerCase();
    for (final relation in values) {
      if (relation.name == key) return relation;
    }
    return other;
  }
}
