import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';

/// A draft somebody else filled in before opening the form, with the names of its picked ids
/// (the draft keeps only the ids).
typedef SmsCampaignPrefill = ({SmsCampaignDraft draft, Map<int, String> names});

/// "Write an SMS" to one student: the form opens with them picked.
SmsCampaignPrefill smsToStudent({required int id, required String name}) => (
  draft: SmsCampaignDraft(type: SmsAudienceType.students, ids: {id}),
  names: {id: name},
);

/// An SMS to everybody who owes this month; the server picks them by itself.
const SmsCampaignPrefill smsToDebtors = (
  draft: SmsCampaignDraft(type: SmsAudienceType.debtors),
  names: {},
);

/// What the "New SMS" form holds; the same body goes to the preview and to the campaign, so what
/// was previewed is what is sent (`api/sms-campaigns.md`).
class SmsCampaignDraft {
  const SmsCampaignDraft({
    this.type = SmsAudienceType.groups,
    this.ids = const {},
    this.phoneNumbers = '',
    this.recipients = SmsAudienceRecipients.students,
    this.onlyActive = true,
    this.text = '',
    this.scheduledAt,
  });

  /// "Repeat": the same text to the same kind of audience. Groups, cohorts and students are
  /// picked again: the campaign keeps only their names.
  factory SmsCampaignDraft.repeat(SmsCampaign campaign) => SmsCampaignDraft(
    type: campaign.audienceType ?? SmsAudienceType.groups,
    phoneNumbers: campaign.phoneNumbers.join('\n'),
    recipients: campaign.audienceRecipients ?? SmsAudienceRecipients.students,
    text: campaign.text,
  );

  final SmsAudienceType type;

  /// The picked groups, cohorts or students (by [type]).
  final Set<int> ids;

  /// Numbers typed one per line or separated by commas.
  final String phoneNumbers;
  final SmsAudienceRecipients recipients;
  final bool onlyActive;
  final String text;

  /// A moment of Dushanbe time to send it at; `null` — right away.
  final DateTime? scheduledAt;

  SmsCampaignDraft copyWith({
    SmsAudienceType? type,
    Set<int>? ids,
    String? phoneNumbers,
    SmsAudienceRecipients? recipients,
    bool? onlyActive,
    String? text,
    DateTime? Function()? scheduledAt,
  }) => SmsCampaignDraft(
    type: type ?? this.type,
    ids: ids ?? this.ids,
    phoneNumbers: phoneNumbers ?? this.phoneNumbers,
    recipients: recipients ?? this.recipients,
    onlyActive: onlyActive ?? this.onlyActive,
    text: text ?? this.text,
    scheduledAt: scheduledAt != null ? scheduledAt() : this.scheduledAt,
  );

  /// The numbers of [phoneNumbers], one per entry.
  List<String> get phoneList => [
    for (final part in phoneNumbers.split(RegExp(r'[\n,;]')))
      if (part.trim().isNotEmpty) part.trim(),
  ];

  /// The body of the preview and of the campaign; [centerId] only for a SuperAdmin.
  Map<String, dynamic> toJson({int? centerId, String? idempotencyKey}) {
    final at = scheduledAt;
    return {
      'centerId': centerId,
      'audience': {
        'type': type.index,
        if (type.takesIds) 'ids': ids.toList(),
        if (type == SmsAudienceType.phoneNumbers) 'phoneNumbers': phoneList,
        if (type.hasStudents) 'recipients': recipients.index,
        if (type != SmsAudienceType.employees &&
            type != SmsAudienceType.phoneNumbers)
          'onlyActive': onlyActive,
      },
      'text': text,
      'scheduledAt': at == null
          ? null
          : '${formatApiDate(at)}T${_hm(at)}:00+05:00',
      'idempotencyKey': ?idempotencyKey,
    };
  }

  static String _hm(DateTime at) =>
      '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
}
