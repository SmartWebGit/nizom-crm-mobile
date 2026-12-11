import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

part 'cash_day.freezed.dart';
part 'cash_day.g.dart';

/// One day of the branch's money from `GET /api/Transaction/daily-summary`
/// (`nizom-docs/api/transactions.md`): every payment in and out, cancellations already taken off.
@Freezed(toJson: false)
abstract class CashDay with _$CashDay {
  const factory CashDay({
    @JsonKey(fromJson: parseDate) DateTime? date,
    @Default(0) num income,

    /// Without salaries for an Admin (`api/salary-visibility.md`).
    @Default(0) num expense,

    /// `null` for an Admin: without salaries the difference would mislead.
    num? netBalance,
  }) = _CashDay;

  factory CashDay.fromJson(Map<String, dynamic> json) =>
      _$CashDayFromJson(json);
}

/// Today's money beside yesterday's, for scale. A day the server did not send counts as zero.
class CashToday {
  const CashToday({required this.today, this.yesterday});

  final CashDay today;
  final CashDay? yesterday;
}
