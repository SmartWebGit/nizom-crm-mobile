import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// How the signed-in parent is related to a student (`relation` in `GET /api/parent/children`).
enum ParentRelation {
  father('Father'),
  mother('Mother'),
  grandfather('Grandfather'),
  grandmother('Grandmother'),
  brother('Brother'),
  sister('Sister'),
  uncle('Uncle'),
  aunt('Aunt'),
  other('Other');

  const ParentRelation(this.apiValue);

  final String apiValue;

  static ParentRelation parse(Object? value) {
    final text = nonEmptyString(value);
    if (text == null) return ParentRelation.other;
    for (final relation in values) {
      if (relation.apiValue == text) return relation;
    }
    return ParentRelation.other;
  }
}

/// One child returned by `GET /api/parent/children` (`nizom-docs/api/parent-auth.md`).
class ParentChild {
  const ParentChild({
    required this.id,
    required this.fullName,
    required this.centerId,
    required this.centerName,
    required this.relation,
    this.imagePath,
  });

  /// `Student.Id` — matches `extra.studentId` in the parent's notifications.
  final int id;
  final String fullName;
  final int centerId;
  final String centerName;
  final ParentRelation relation;
  final String? imagePath;

  factory ParentChild.fromJson(Map<String, dynamic> json) {
    return ParentChild(
      id: looseInt(json['id']) ?? 0,
      fullName: trimmedString(json['fullName']),
      centerId: looseInt(json['centerId']) ?? 0,
      centerName: trimmedString(json['centerName']),
      relation: ParentRelation.parse(json['relation']),
      imagePath: nonEmptyString(json['imagePath']),
    );
  }
}
