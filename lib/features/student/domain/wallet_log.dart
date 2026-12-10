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

    /// The server's note (language of the request): the month and group of a charge.
    @JsonKey(fromJson: nonEmptyString) String? note,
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

  /// The month a charge or a discount is for, read from the server's note ("11.2026 - …"): the
  /// note itself is a server text in one language and is never shown. `null` for other operations
  /// or a note without a month.
  ({int month, int year})? get noteMonth =>
      operation == WalletOperation.monthlyCharge ||
          operation == WalletOperation.discount
      ? monthInText(note)
      : null;

  /// The cashier who made the operation; `null` for an automatic one.
  String? get cashierName => performedByUserId == null ? null : performedByName;

  factory WalletLog.fromJson(Map<String, dynamic> json) =>
      _$WalletLogFromJson(json);
}
