import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';

/// The label the cash-desk SMS must keep: the link to the online receipt.
const smsReceiptLinkPlaceholder = '{receipt_link}';

/// One event of the catalogue (`GET /api/sms-templates/events`) and the labels its text may hold.
class SmsEventInfo {
  const SmsEventInfo({required this.event, required this.placeholders});

  final SmsEventType event;

  /// Names without the braces (`full_name`).
  final List<String> placeholders;

  /// `null` for an event this app does not know yet: it is left out.
  static SmsEventInfo? fromJson(Map<String, dynamic> json) {
    final event = SmsEventType.parse(json['eventType']);
    if (event == null) return null;
    final raw = json['placeholders'];
    return SmsEventInfo(
      event: event,
      placeholders: [
        if (raw is List)
          for (final item in raw)
            if (item is String && item.trim().isNotEmpty) item.trim(),
      ],
    );
  }
}

/// The branch's text and switch of one event (`GET /api/sms-templates`).
class SmsTemplate {
  const SmsTemplate({
    required this.event,
    required this.isEnabled,
    required this.language,
    required this.customBody,
    required this.defaultBody,
    this.enabledCentersCount,
    this.centersCount,
  });

  factory SmsTemplate.fromJson(Map<String, dynamic> json, SmsEventType event) =>
      SmsTemplate(
        event: event,
        isEnabled: json['isEnabled'] != false,
        language: nonEmptyString(json['language']),
        customBody: nonEmptyString(json['customBody']),
        defaultBody: trimmedString(json['defaultBody']),
        enabledCentersCount: looseInt(json['enabledCentersCount']),
        centersCount: looseInt(json['centersCount']),
      );

  final SmsEventType event;
  final bool isEnabled;

  /// `tg`, `ru` or `en`: the language of the two texts.
  final String? language;
  final String? customBody;
  final String defaultBody;

  /// A SuperAdmin's "all branches": in how many of how many branches the event is on.
  final int? enabledCentersCount;
  final int? centersCount;

  /// The text that goes out: the branch's own, or the standard one.
  String get body => customBody ?? defaultBody;

  bool get isUsingDefault => customBody == null;

  /// On in some branches, off in others (only in "all branches").
  bool get isPartlyEnabled {
    final on = enabledCentersCount;
    final total = centersCount;
    return on != null && total != null && on > 0 && on < total;
  }
}

/// The events of a branch with their texts, in the catalogue's order.
class SmsTemplatesList {
  const SmsTemplatesList({required this.events, required this.templates});

  final List<SmsEventInfo> events;
  final Map<SmsEventType, SmsTemplate> templates;

  /// The language of the texts on screen; `null` when the server did not say.
  String? get language {
    for (final template in templates.values) {
      if (template.language != null) return template.language;
    }
    return null;
  }
}
