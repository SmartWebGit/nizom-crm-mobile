import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';

/// A problem or a warning of the preview, and the place of the form it is about (`field`: `text`,
/// `audience`, `balance`, `limits`, `provider`, `schedule`). The server writes [message] in the
/// language of the request; it has no code to translate by.
class SmsIssue {
  const SmsIssue({required this.field, required this.message});

  final String field;
  final String message;

  static List<SmsIssue> listFrom(Object? value) => [
    if (value is List)
      for (final item in value)
        if (item is Map<String, dynamic>)
          if (nonEmptyString(item['message']) case final message?)
            SmsIssue(field: trimmedString(item['field']), message: message),
  ];
}

/// One recipient of the preview with the text they would get.
class SmsPreviewSample {
  const SmsPreviewSample({
    required this.name,
    required this.phoneNumber,
    required this.text,
    this.recipientType,
    this.skipReason,
  });

  factory SmsPreviewSample.fromJson(Map<String, dynamic> json) =>
      SmsPreviewSample(
        name: trimmedString(json['name']),
        phoneNumber: trimmedString(json['phoneNumber']),
        text: trimmedString(json['text']),
        recipientType: SmsRecipientType.parse(json['recipientType']),
        skipReason: SmsSkipReason.parse(json['skipReason']),
      );

  final String name;
  final String phoneNumber;
  final String text;
  final SmsRecipientType? recipientType;

  /// `null` — gets the SMS; otherwise no number or a wrong one.
  final SmsSkipReason? skipReason;
}

/// `POST /api/sms/campaigns/preview`: whom it reaches, what it costs and whether it may go.
class SmsCampaignPreview {
  const SmsCampaignPreview({
    required this.recipients,
    required this.canSend,
    this.skippedNoPhone = 0,
    this.skippedInvalidPhone = 0,
    this.excludedDuplicates = 0,
    this.excludedInactive = 0,
    this.placeholders = const [],
    this.maxPartsPerRecipient = 0,
    this.totalParts = 0,
    this.chargesCenterBalance = true,
    this.centerBalance,
    this.lowThreshold,
    this.maxPartsPerMessage,
    this.quietHoursEndsAt,
    this.problems = const [],
    this.warnings = const [],
    this.sample = const [],
  });

  factory SmsCampaignPreview.fromJson(Map<String, dynamic> json) {
    final limits = jsonObject(json['limits']);
    final placeholders = json['placeholders'];
    final sample = json['sample'];
    return SmsCampaignPreview(
      recipients: looseInt(json['recipients']) ?? 0,
      canSend: json['canSend'] == true,
      skippedNoPhone: looseInt(json['skippedNoPhone']) ?? 0,
      skippedInvalidPhone: looseInt(json['skippedInvalidPhone']) ?? 0,
      excludedDuplicates: looseInt(json['excludedDuplicates']) ?? 0,
      excludedInactive: looseInt(json['excludedInactive']) ?? 0,
      placeholders: [
        if (placeholders is List)
          for (final item in placeholders)
            if (item is String) item,
      ],
      maxPartsPerRecipient: looseInt(json['maxPartsPerRecipient']) ?? 0,
      totalParts: looseInt(json['totalParts']) ?? 0,
      chargesCenterBalance: json['chargesCenterBalance'] != false,
      centerBalance: looseInt(json['centerBalance']),
      lowThreshold: looseInt(json['lowThreshold']),
      maxPartsPerMessage: looseInt(limits?['maxPartsPerMessage']),
      quietHoursEndsAt: limits?['inQuietHours'] == true
          ? parseDate(limits?['quietHoursEndsAt'])
          : null,
      problems: SmsIssue.listFrom(json['problems']),
      warnings: SmsIssue.listFrom(json['warnings']),
      sample: [
        if (sample is List)
          for (final item in sample)
            if (item is Map<String, dynamic>) SmsPreviewSample.fromJson(item),
      ],
    );
  }

  /// Get the SMS.
  final int recipients;
  final bool canSend;
  final int skippedNoPhone;
  final int skippedInvalidPhone;
  final int excludedDuplicates;
  final int excludedInactive;

  /// The labels this audience may use, without braces.
  final List<String> placeholders;
  final int maxPartsPerRecipient;

  /// SMS in all: what the balance pays.
  final int totalParts;
  final bool chargesCenterBalance;
  final int? centerBalance;
  final int? lowThreshold;
  final int? maxPartsPerMessage;

  /// The moment chosen falls into the quiet hours: when they end (Dushanbe time).
  final DateTime? quietHoursEndsAt;
  final List<SmsIssue> problems;
  final List<SmsIssue> warnings;
  final List<SmsPreviewSample> sample;

  /// The balance after the campaign, when the branch pays for it.
  int? get balanceAfter {
    final balance = centerBalance;
    return chargesCenterBalance && balance != null
        ? balance - totalParts
        : null;
  }
}
