/// What the classroom form sends (`POST` and `PUT /api/Classroom`, JSON).
class ClassroomForm {
  const ClassroomForm({
    required this.name,
    required this.description,
    required this.capacity,
    required this.isActive,
  });

  final String name;
  final String description;
  final int? capacity;
  final bool isActive;

  /// A new classroom: a SuperAdmin names the branch in [centerId] (the others' is not read). The
  /// server makes a new classroom active.
  Map<String, Object?> toCreateJson({int? centerId}) => {
    'name': name.trim(),
    'description': description.trim(),
    'capacity': capacity,
    'centerId': ?centerId,
  };

  /// An edit replaces every field of classroom [id].
  Map<String, Object?> toUpdateJson(int id) => {
    'id': id,
    'name': name.trim(),
    'description': description.trim(),
    'capacity': capacity,
    'isActive': isActive,
  };
}

/// What the classroom form checks before sending: a name, and seats from 1 to 200 when given.
abstract final class ClassroomFormRules {
  static const nameMax = 100;
  static const descriptionMax = 500;
  static const capacityMax = 200;

  static bool validName(String raw) {
    final name = raw.trim();
    return name.isNotEmpty && name.length <= nameMax;
  }

  /// Empty is "not set"; otherwise 1 to [capacityMax].
  static bool validCapacity(String raw) {
    if (raw.trim().isEmpty) return true;
    final seats = int.tryParse(raw.trim());
    return seats != null && seats >= 1 && seats <= capacityMax;
  }

  static int? parseCapacity(String raw) => int.tryParse(raw.trim());
}
