import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status.dart';

/// The age brackets of the age chip. The web asks for an exact «from» and «to»; on a phone a
/// bracket is one tap (`minAge` and `maxAge` of `GET /Student/filter`, both included).
enum StudentAgeRange {
  under12(maxAge: 11),
  teen(minAge: 12, maxAge: 17),
  young(minAge: 18, maxAge: 24),
  adult(minAge: 25);

  const StudentAgeRange({this.minAge, this.maxAge});

  final int? minAge;
  final int? maxAge;
}

/// The chips above the staff's students list, as the web's filters
/// (`GET /Student/filter`: `active`, `paymentStatus`, `groupId`, `courseId`, `gender`,
/// `minAge`, `maxAge`, `birthdayFrom`, `birthdayTo`). `null` = no filter. The search lives in
/// `myStudentsSearchProvider`.
class StudentsFilter {
  const StudentsFilter({
    this.status,
    this.payment,
    this.groupId,
    this.courseId,
    this.gender,
    this.age,
    this.birthYear,
  });

  /// The student's own status (`ActiveStatus`, same values as [GroupStatus]).
  final GroupStatus? status;
  final PaymentStatus? payment;
  final int? groupId;
  final int? courseId;
  final Gender? gender;
  final StudentAgeRange? age;

  /// Born in this year. The web asks for two full dates; children are gathered by the year, and on
  /// a phone it is one tap.
  final int? birthYear;

  bool get isSet =>
      status != null ||
      payment != null ||
      groupId != null ||
      courseId != null ||
      gender != null ||
      age != null ||
      birthYear != null;
}
