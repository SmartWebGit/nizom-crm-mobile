import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// The nine counters of a summary row or a campaign (`api/sms-monitoring.md`, "Сводка").
class SmsCounters {
  const SmsCounters({
    this.total = 0,
    this.queued = 0,
    this.sent = 0,
    this.failed = 0,
    this.blocked = 0,
    this.skipped = 0,
    this.delivered = 0,
    this.undelivered = 0,
    this.chargedParts = 0,
  });

  factory SmsCounters.fromJson(Map<String, dynamic>? json) => json == null
      ? const SmsCounters()
      : SmsCounters(
          total: looseInt(json['total']) ?? 0,
          queued: looseInt(json['queued']) ?? 0,
          sent: looseInt(json['sent']) ?? 0,
          failed: looseInt(json['failed']) ?? 0,
          blocked: looseInt(json['blocked']) ?? 0,
          skipped: looseInt(json['skipped']) ?? 0,
          delivered: looseInt(json['delivered']) ?? 0,
          undelivered: looseInt(json['undelivered']) ?? 0,
          chargedParts: looseInt(json['chargedParts']) ?? 0,
        );

  final int total;
  final int queued;
  final int sent;
  final int failed;
  final int blocked;
  final int skipped;
  final int delivered;
  final int undelivered;
  final int chargedParts;

  /// Did not go at all: refused by the provider, no balance, or skipped on purpose.
  int get notSent => failed + blocked + skipped;
}

/// The branch's SMS balance in the summary; `null` when the branch has no SMS limit.
class SmsBalance {
  const SmsBalance({
    required this.balance,
    required this.lowThreshold,
    required this.isLow,
    this.estimatedDaysLeft,
  });

  static SmsBalance? fromJson(Object? value) {
    final json = jsonObject(value);
    final balance = looseInt(json?['balance']);
    if (json == null || balance == null) return null;
    return SmsBalance(
      balance: balance,
      lowThreshold: looseInt(json['lowThreshold']) ?? 0,
      isLow: json['isLow'] == true,
      estimatedDaysLeft: looseInt(json['estimatedDaysLeft']),
    );
  }

  final int balance;
  final int lowThreshold;
  final bool isLow;
  final int? estimatedDaysLeft;
}

/// `GET /api/sms/summary`: the period's totals and the balance.
class SmsSummary {
  const SmsSummary({required this.totals, this.balance});

  factory SmsSummary.fromJson(Map<String, dynamic> json) => SmsSummary(
    totals: SmsCounters.fromJson(jsonObject(json['totals'])),
    balance: SmsBalance.fromJson(json['balance']),
  );

  final SmsCounters totals;
  final SmsBalance? balance;
}
