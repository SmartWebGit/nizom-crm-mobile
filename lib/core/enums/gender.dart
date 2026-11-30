/// Biological / profile gender matching the backend `Gender` enum (`0` = Male, `1` = Female).
enum Gender {
  male(0),
  female(1);

  const Gender(this.value);

  final int value;

  /// `null` when missing or unrecognized so unexpected API values never crash the UI.
  static Gender? fromValue(Object? raw) {
    final parsed = switch (raw) {
      final int v => v,
      final num v => v.toInt(),
      final String s => int.tryParse(s.trim()),
      _ => null,
    };
    if (parsed == null) return null;
    for (final gender in values) {
      if (gender.value == parsed) return gender;
    }
    return null;
  }
}
