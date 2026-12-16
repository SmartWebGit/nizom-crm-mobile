import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_counters.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';

/// One SMS campaign (`GET /api/sms/campaigns`, `…/{id}`).
class SmsCampaign {
  const SmsCampaign({
    required this.id,
    required this.status,
    required this.text,
    required this.counters,
    this.audienceType,
    this.audienceRecipients,
    this.audienceNames = const [],
    this.phoneNumbers = const [],
    this.totalRecipients = 0,
    this.initiatedByName,
    this.createdAt,
    this.scheduledAt,
    this.cancelledByName,
  });

  factory SmsCampaign.fromJson(Map<String, dynamic> json) {
    final audience = jsonObject(json['audience']);
    return SmsCampaign(
      id: looseInt(json['id']) ?? 0,
      status:
          SmsCampaignStatus.parse(json['status']) ??
          SmsCampaignStatus.completed,
      text: trimmedString(json['text']),
      counters: SmsCounters.fromJson(json),
      audienceType: SmsAudienceType.parse(
        audience?['type'] ?? json['audienceType'],
      ),
      audienceRecipients: SmsAudienceRecipients.parse(
        audience?['recipients'] ?? json['audienceRecipients'],
      ),
      audienceNames: _strings(audience?['names']),
      phoneNumbers: _strings(audience?['phoneNumbers']),
      totalRecipients: looseInt(json['totalRecipients']) ?? 0,
      initiatedByName: nonEmptyString(json['initiatedByName']),
      createdAt: parseDate(json['createdAt']),
      scheduledAt: parseDate(json['scheduledAt']),
      cancelledByName: nonEmptyString(json['cancelledByName']),
    );
  }

  static List<String> _strings(Object? value) => [
    if (value is List)
      for (final item in value)
        if (item is String && item.trim().isNotEmpty) item.trim(),
  ];

  final int id;
  final SmsCampaignStatus status;
  final String text;
  final SmsCounters counters;
  final SmsAudienceType? audienceType;
  final SmsAudienceRecipients? audienceRecipients;

  /// The picked groups, cohorts or students, in the order they were picked.
  final List<String> audienceNames;
  final List<String> phoneNumbers;
  final int totalRecipients;
  final String? initiatedByName;
  final DateTime? createdAt;
  final DateTime? scheduledAt;
  final String? cancelledByName;
}
