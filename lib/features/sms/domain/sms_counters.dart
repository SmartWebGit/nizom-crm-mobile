import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';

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

  SmsCounters operator +(SmsCounters other) => SmsCounters(
    total: total + other.total,
    queued: queued + other.queued,
    sent: sent + other.sent,
    failed: failed + other.failed,
    blocked: blocked + other.blocked,
    skipped: skipped + other.skipped,
    delivered: delivered + other.delivered,
    undelivered: undelivered + other.undelivered,
    chargedParts: chargedParts + other.chargedParts,
  );
}

/// The counters of one event, one source and one day of the summary.
typedef SmsEventCounters = ({SmsEventType? event, SmsCounters counters});
typedef SmsSourceCounters = ({SmsSource? source, SmsCounters counters});
typedef SmsDayCounters = ({DateTime day, SmsCounters counters});

/// The branch's SMS balance in the summary; `null` when the branch has no SMS limit.
class SmsBalance {
  const SmsBalance({
    required this.balance,
    required this.lowThreshold,
    required this.isLow,
    this.averageDailyUsage = 0,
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
      averageDailyUsage: looseNum(json['averageDailyUsage']) ?? 0,
      estimatedDaysLeft: looseInt(json['estimatedDaysLeft']),
    );
  }

  final int balance;
  final int lowThreshold;
  final bool isLow;

  /// SMS a day over the last 30 days.
  final num averageDailyUsage;

  /// `null` when nothing was spent in the last 30 days.
  final int? estimatedDaysLeft;
}

/// `GET /api/sms/summary`: the period's totals, by event, by source and day by day, and the
/// balance.
class SmsSummary {
  const SmsSummary({
    required this.totals,
    this.byEvent = const [],
    this.bySource = const [],
    this.byDay = const [],
    this.balance,
  });

  factory SmsSummary.fromJson(Map<String, dynamic> json) => SmsSummary(
    totals: SmsCounters.fromJson(jsonObject(json['totals'])),
    byEvent: [
      for (final row in _rows(json, 'byEvent'))
        (
          event: SmsEventType.parse(row['eventType']),
          counters: SmsCounters.fromJson(row),
        ),
    ],
    bySource: [
      for (final row in _rows(json, 'bySource'))
        (
          source: SmsSource.parse(row['source']),
          counters: SmsCounters.fromJson(row),
        ),
    ],
    byDay: [
      for (final row in _rows(json, 'byDay'))
        // Already a day of Dushanbe, not a moment in UTC.
        if (parseDay(row['date']) case final day?)
          (day: day, counters: SmsCounters.fromJson(row)),
    ],
    balance: SmsBalance.fromJson(json['balance']),
  );

  static List<Map<String, dynamic>> _rows(
    Map<String, dynamic> json,
    String key,
  ) => (objectList(json, key) as List<Map<String, dynamic>>?) ?? const [];

  final SmsCounters totals;

  /// The busiest first.
  final List<SmsEventCounters> byEvent;
  final List<SmsSourceCounters> bySource;

  /// Every day of the period, the empty ones too.
  final List<SmsDayCounters> byDay;
  final SmsBalance? balance;

  /// SMS stopped because the balance ran out, and it is still empty. After a top-up the period's
  /// blocked ones are history: still counted, but no longer an alarm.
  bool get isBalanceOut =>
      totals.blocked > 0 && (balance == null || balance!.balance <= 0);
}
