import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// A course of the branch (`GetCourseDto`, `nizom-docs/api/courses.md`): what is taught, its price
/// a month and how many months it lasts. Groups are opened from a course. Its status is the
/// backend's `ActiveStatus`, the same values as a group's, so [GroupStatus] reads it.
class Course {
  const Course({
    required this.id,
    required this.name,
    this.description,
    this.durationInMonth,
    this.price,
    this.status,
    this.imageUrl,
    this.centerId,
    this.centerName,
  });

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    id: looseInt(json['id']) ?? 0,
    name: trimmedString(json['courseName']),
    description: nonEmptyString(json['description']),
    durationInMonth: looseInt(json['durationInMonth']),
    price: looseNum(json['price']),
    status: GroupStatus.fromValue(looseInt(json['status'])),
    imageUrl: fileUrl(json['imagePath']),
    centerId: looseInt(json['centerId']),
    centerName: nonEmptyString(json['centerName']),
  );

  final int id;
  final String name;
  final String? description;
  final int? durationInMonth;

  /// The price a month, TJS.
  final num? price;

  /// `null` for a value this app does not know.
  final GroupStatus? status;
  final String? imageUrl;

  /// The branch of the course; an edit must send it back (`PUT /api/Course`).
  final int? centerId;

  /// Only in the list (`GET /api/Course/filter`), for a SuperAdmin who sees every branch.
  final String? centerName;
}
