import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'debt_row.freezed.dart';
part 'debt_row.g.dart';

/// One unpaid month of one group from `GET /api/Dashboard/debts` (`nizom-docs/api/dashboard.md`):
/// overdue rows first, then the bigger debt.
@Freezed(toJson: false)
abstract class DebtRow with _$DebtRow {
  const factory DebtRow({
    @JsonKey(defaultValue: 0) required int studentId,
    @JsonKey(defaultValue: '') required String studentName,
    @JsonKey(fromJson: nonEmptyString) String? phoneNumber,

    /// The first parent's phone.
    @JsonKey(fromJson: nonEmptyString) String? guardianPhone,

    /// The course group, or the cohort of a cluster.
    @JsonKey(defaultValue: '') required String groupName,

    /// What is left to pay: charged minus the discount minus what was paid.
    @Default(0) num balance,

    /// The same before it was rounded to a whole somoni on a transfer; `null` when it was not.
    num? exactBalance,
    @JsonKey(fromJson: parseDate) DateTime? dueDate,
    @Default(false) bool isOverdue,
  }) = _DebtRow;

  factory DebtRow.fromJson(Map<String, dynamic> json) =>
      _$DebtRowFromJson(json);
}

/// Totals over every debt row of the month, not one page.
@Freezed(toJson: false)
abstract class DebtSummary with _$DebtSummary {
  const factory DebtSummary({
    @Default(0) int uniqueDebtors,
    @Default(0) num totalBalance,
    @Default(0) int overdueCount,
  }) = _DebtSummary;

  factory DebtSummary.fromJson(Map<String, dynamic> json) =>
      _$DebtSummaryFromJson(json);
}
