import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'payroll_failures.freezed.dart';
part 'payroll_failures.g.dart';

/// A person a step did not work for, and the server's own words why (`null`: it did not say).
typedef PayrollFailure = ({String name, String? message});

List<PayrollFailure> _readFailures(Object? value) => [
  if (value is List)
    for (final item in value)
      if (item is Map<String, dynamic> && item['success'] != true)
        (
          name: trimmedString(item['fullName']),
          message: nonEmptyString(item['message']),
        ),
];

/// The answer of `approve-bulk` and `pay-bulk`: how many went through, and each refusal's reason.
@Freezed(toJson: false)
abstract class PayrollBulkResult with _$PayrollBulkResult {
  const factory PayrollBulkResult({
    @Default(0) int requested,
    @Default(0) int succeeded,

    /// What went through, approved or paid.
    @Default(0) num succeededNetAmount,
    @JsonKey(name: 'items', fromJson: _readFailures)
    @Default(<PayrollFailure>[])
    List<PayrollFailure> failures,
  }) = _PayrollBulkResult;

  const PayrollBulkResult._();

  factory PayrollBulkResult.fromJson(Map<String, dynamic> json) =>
      _$PayrollBulkResultFromJson(json);

  int get failed => requested - succeeded;
}
