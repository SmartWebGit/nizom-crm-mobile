import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';

/// One movement of the branch's SMS balance (`GET /api/sms/balance/transactions`; the details of an
/// SMS list its own ones in the same shape).
class SmsBalanceMovement {
  const SmsBalanceMovement({
    required this.id,
    required this.delta,
    this.type,
    this.comment,
    this.byName,
    this.smsLogId,
    this.createdAt,
  });

  factory SmsBalanceMovement.fromJson(Map<String, dynamic> json) =>
      SmsBalanceMovement(
        id: looseInt(json['id']) ?? 0,
        delta: looseInt(json['delta']) ?? 0,
        type: SmsLedgerType.parse(json['type']),
        comment: nonEmptyString(json['comment']),
        byName: nonEmptyString(json['performedByUserName']),
        smsLogId: looseInt(json['smsLogId']),
        createdAt: parseDate(json['createdAt']),
      );

  final int id;

  /// SMS added to the balance (above zero) or taken from it (below).
  final int delta;
  final SmsLedgerType? type;
  final String? comment;

  /// Who did it by hand; `null` when the system did.
  final String? byName;

  /// The SMS it was taken for or returned from.
  final int? smsLogId;
  final DateTime? createdAt;
}
