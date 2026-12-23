import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'wallet_log.freezed.dart';
part 'wallet_log.g.dart';

/// One change of a student's wallet balance (`GET /api/StudentAccounts/student/{id}/logs`,
/// `nizom-docs/api/students.md` §8, `api/wallet.md` §4). Newest first.
@Freezed(toJson: false)
abstract class WalletLog with _$WalletLog {
  const factory WalletLog({
    @JsonKey(defaultValue: 0) required int id,

    /// Signed: a top-up is positive, a charge negative.
    @JsonKey(defaultValue: 0) required num amount,
    @JsonKey(name: 'typeKey', fromJson: WalletOperation.fromKey)
    required WalletOperation operation,

    /// The server's caption of the operation, in the language of the request; shown only for a
    /// kind this app does not know.
    @JsonKey(fromJson: nonEmptyString) String? type,

    /// The server's note, a ready phrase of a charge. Never shown: the month and the group come in
    /// their own fields.
    @JsonKey(fromJson: nonEmptyString) String? note,

    /// The month a charge or a discount is for, and the course group it pays.
    int? forYear,
    int? forMonth,
    @JsonKey(fromJson: nonEmptyString) String? groupName,
    @JsonKey(fromJson: PaymentMethod.fromValue) PaymentMethod? paymentMethod,
    @JsonKey(fromJson: parseDate) DateTime? createdAt,

    /// The cash desk cancelled this operation; [reversalReason] says why.
    @JsonKey(defaultValue: false) required bool isReversed,
    @JsonKey(fromJson: nonEmptyString) String? reversalReason,
    @JsonKey(fromJson: nonEmptyString) String? clusterGroupName,

    /// The cashier who made it; `null` for an automatic operation (the server then names it
    /// "System" in its own language, so [performedByName] is shown only with an id).
    int? performedByUserId,
    @JsonKey(fromJson: nonEmptyString) String? performedByName,

    /// The online receipt of the operation (`GET /api/OnlineReceipt/{code}`); `null`: none.
    @JsonKey(fromJson: nonEmptyString) String? receiptCode,
  }) = _WalletLog;

  const WalletLog._();

  /// The month a charge or a discount is for; `null` for other operations and for the oldest ones.
  /// A server without the fields yet (before 2026-12-21) has it only in the note ("11.2026 - …").
  ({int month, int year})? get chargedMonth {
    final year = forYear;
    final month = forMonth;
    if (year != null && month != null) return (month: month, year: year);
    return operation == WalletOperation.monthlyCharge ||
            operation == WalletOperation.discount
        ? monthInText(note)
        : null;
  }

  /// The cashier who made the operation; `null` for an automatic one.
  String? get cashierName => performedByUserId == null ? null : performedByName;

  factory WalletLog.fromJson(Map<String, dynamic> json) =>
      _$WalletLogFromJson(json);
}
