import 'package:nizom_crm_mobile/core/enums/payment_state.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// A student of a cluster group: `GET /api/ClusterGroup/{id}/students` and `/left-students`
/// (`ClusterGroupStudent` in the web's `types/clusterGroup.ts`).
class CohortStudent {
  const CohortStudent({
    required this.studentId,
    required this.studentName,
    this.phoneNumber,
    this.imageUrl,
    this.isLeft = false,
    this.leftReason,
    this.joinDate,
    this.leaveDate,
    this.paymentState,
    this.upcomingDueDate,
    this.upcomingAmount,
  });

  factory CohortStudent.fromJson(Map<String, dynamic> json) => CohortStudent(
    studentId: looseInt(json['studentId']) ?? 0,
    studentName: trimmedString(json['studentName']),
    phoneNumber: nonEmptyString(json['phoneNumber']),
    imageUrl: fileUrl(json['imagePath']),
    isLeft: json['isLeft'] == true,
    leftReason: nonEmptyString(json['leftReason']),
    joinDate: parseDate(json['joinDate']),
    leaveDate: parseDate(json['leaveDate']),
    paymentState: PaymentState.fromValue(json['paymentState']),
    upcomingDueDate: parseDate(json['upcomingDueDate']),
    upcomingAmount: looseNum(json['upcomingAmount']),
  );

  final int studentId;
  final String studentName;
  final String? phoneNumber;
  final String? imageUrl;
  final bool isLeft;

  /// Why they left; a transfer writes the new group's name here.
  final String? leftReason;
  final DateTime? joinDate;
  final DateTime? leaveDate;

  /// `null` when the finances are hidden from the reader.
  final PaymentState? paymentState;

  /// The nearest unpaid charge, for [PaymentState.awaiting].
  final DateTime? upcomingDueDate;
  final num? upcomingAmount;
}

/// The answer to `POST /api/ClusterGroup/{id}/students`.
class CohortStudentsAdded {
  const CohortStudentsAdded({
    this.added = 0,
    this.skipped = 0,
    this.insufficientBalance = 0,
  });

  factory CohortStudentsAdded.fromJson(Map<String, dynamic> json) =>
      CohortStudentsAdded(
        added: looseInt(json['added']) ?? 0,
        skipped: looseInt(json['skipped']) ?? 0,
        insufficientBalance: looseInt(json['insufficientBalance']) ?? 0,
      );

  final int added;

  /// Already in the group: not an error.
  final int skipped;

  /// Added, but their wallet could not pay the month: they are debtors now.
  final int insufficientBalance;
}
