import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'group_billing.freezed.dart';
part 'group_billing.g.dart';

/// The period a group pays for now and when the next payment is (`billingPeriod` of
/// `GET /api/Group/{id}`, `nizom-docs/api/groups.md`). No block at all: the group does not run.
@Freezed(toJson: false)
abstract class GroupBilling with _$GroupBilling {
  const factory GroupBilling({
    /// `null`: the payments start later than today.
    @JsonKey(fromJson: parseDay) DateTime? currentPeriodStart,

    /// The day the next period starts: the last day of this one is the day before.
    @JsonKey(fromJson: parseDay) DateTime? currentPeriodEnd,

    /// `null`: the group ends before another period.
    @JsonKey(fromJson: parseDay) DateTime? nextPaymentDate,
  }) = _GroupBilling;

  factory GroupBilling.fromJson(Map<String, dynamic> json) =>
      _$GroupBillingFromJson(json);
}

/// What one student of a group pays for now (`student.billing` of
/// `GET /api/StudentGroup/group/{id}`, `nizom-docs/api/student-groups.md`). A student who joined
/// later has a shorter first period than the group.
@Freezed(toJson: false)
abstract class StudentBilling with _$StudentBilling {
  const factory StudentBilling({
    /// `null`: nothing is charged for today.
    @JsonKey(fromJson: parseDay) DateTime? currentPeriodStart,
    @JsonKey(fromJson: parseDay) DateTime? currentPeriodEnd,

    /// With the discount and the share of a month that is not whole.
    @JsonKey(fromJson: looseNum) num? currentAmount,
    @JsonKey(name: 'currentStatus', fromJson: _isPaid) required bool isPaid,

    /// Not paid and due by today, in this group; the wallet balance is not taken off.
    @JsonKey(defaultValue: 0) required num unpaidDueAmount,
    @JsonKey(fromJson: parseDay) DateTime? nextPaymentDate,
  }) = _StudentBilling;

  const StudentBilling._();

  factory StudentBilling.fromJson(Map<String, dynamic> json) =>
      _$StudentBillingFromJson(json);

  /// The same days as the whole group's: no need to repeat them in the student's row.
  bool isPeriodOf(GroupBilling? group) =>
      group != null &&
      currentPeriodStart == group.currentPeriodStart &&
      currentPeriodEnd == group.currentPeriodEnd;
}

bool _isPaid(Object? value) => value == 'Paid';
