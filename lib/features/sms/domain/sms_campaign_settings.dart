import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

/// The branch's limits for campaigns (`GET/PUT /api/sms/campaign-settings`).
class SmsCampaignSettings {
  const SmsCampaignSettings({
    this.dailySmsLimit,
    this.maxPartsPerMessage = defaultMaxParts,
    this.quietHoursStart,
    this.quietHoursEnd,
  });

  factory SmsCampaignSettings.fromJson(Map<String, dynamic> json) =>
      SmsCampaignSettings(
        dailySmsLimit: looseInt(json['dailySmsLimit']),
        maxPartsPerMessage:
            looseInt(json['maxPartsPerMessage']) ?? defaultMaxParts,
        quietHoursStart: _hm(json['quietHoursStart']),
        quietHoursEnd: _hm(json['quietHoursEnd']),
      );

  static const defaultMaxParts = 6;
  static const maxPartsLimit = 10;

  /// SMS a day for all campaigns; `null` — no limit.
  final int? dailySmsLimit;
  final int maxPartsPerMessage;

  /// `HH:mm` by Dushanbe; both `null` — no quiet hours.
  final String? quietHoursStart;
  final String? quietHoursEnd;

  static String? _hm(Object? value) {
    final text = nonEmptyString(value);
    return text == null || text.length < 5 ? null : text.substring(0, 5);
  }

  /// The full replacement the server takes.
  Map<String, dynamic> toJson() => {
    'dailySmsLimit': dailySmsLimit,
    'maxPartsPerMessage': maxPartsPerMessage,
    'quietHoursStart': quietHoursStart == null ? null : '$quietHoursStart:00',
    'quietHoursEnd': quietHoursEnd == null ? null : '$quietHoursEnd:00',
  };
}
