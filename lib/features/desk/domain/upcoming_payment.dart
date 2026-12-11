import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'upcoming_payment.freezed.dart';
part 'upcoming_payment.g.dart';

/// A month to pay whose due date comes in the next days, from `GET /api/Dashboard/upcoming-payments`
/// (`nizom-docs/api/dashboard.md`): whom to remind before it turns into a debt. Today's due date is
/// already a debt and is not here.
@Freezed(toJson: false)
abstract class UpcomingPayment with _$UpcomingPayment {
  const factory UpcomingPayment({
    @JsonKey(defaultValue: 0) required int studentId,
    @JsonKey(defaultValue: '') required String fullName,
    @JsonKey(fromJson: nonEmptyString) String? phoneNumber,
    @JsonKey(fromJson: nonEmptyString) String? guardianPhone,
    @JsonKey(defaultValue: '') required String groupName,
    @JsonKey(fromJson: parseDate) DateTime? dueDate,
    @Default(0) num amount,
    @Default(0) num walletBalance,
  }) = _UpcomingPayment;

  const UpcomingPayment._();

  factory UpcomingPayment.fromJson(Map<String, dynamic> json) =>
      _$UpcomingPaymentFromJson(json);

  /// The wallet holds enough for this one payment, so it is taken on the due date by itself.
  /// Only a hint: a student with several groups may owe more than one row, so the phone stays.
  bool get coveredByWallet => amount > 0 && walletBalance >= amount;
}
