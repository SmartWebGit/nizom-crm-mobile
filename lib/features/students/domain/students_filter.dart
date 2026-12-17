import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status.dart';

/// The chips above the staff's students list, as the web's filters
/// (`GET /Student/filter`: `active`, `paymentStatus`, `groupId`, `courseId`, `gender`).
/// `null` = no filter. The search lives in `myStudentsSearchProvider`.
class StudentsFilter {
  const StudentsFilter({
    this.status,
    this.payment,
    this.groupId,
    this.courseId,
    this.gender,
  });

  /// The student's own status (`ActiveStatus`, same values as [GroupStatus]).
  final GroupStatus? status;
  final PaymentStatus? payment;
  final int? groupId;
  final int? courseId;
  final Gender? gender;

  bool get isSet =>
      status != null ||
      payment != null ||
      groupId != null ||
      courseId != null ||
      gender != null;
}
