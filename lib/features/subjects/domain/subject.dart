import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// A subject of the branch ("Math", "Physics"), from `/api/Subject` (`nizom-docs/api/subjects.md`):
/// the menu of a cluster and its subject subgroups are made of them. Not a course.
class Subject {
  const Subject({required this.id, required this.name, this.centerId});

  factory Subject.fromJson(Map<String, dynamic> json) => Subject(
    id: looseInt(json['id']) ?? 0,
    name: trimmedString(json['name']),
    centerId: looseInt(json['centerId']),
  );

  final int id;
  final String name;
  final int? centerId;
}

/// What the subject form checks: a name, as the server trims it. Its uniqueness in the branch is
/// the server's to say.
abstract final class SubjectRules {
  static const nameMax = 100;

  static bool validName(String raw) {
    final name = raw.trim();
    return name.isNotEmpty && name.length <= nameMax;
  }
}
