import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';

/// One SMS of the log (`GET /api/sms/logs`, `GET /api/sms/logs/{id}`). Why it did not go is read
/// from [status], [skipReason] and [deliveryStatus], not from the server's phrases.
class SmsLog {
  const SmsLog({
    required this.id,
    required this.status,
    required this.text,
    required this.phoneNumber,
    this.event,
    this.source,
    this.recipientType,
    this.recipientName,
    this.studentId,
    this.campaignId,
    this.skipReason,
    this.deliveryStatus,
    this.parts = 0,
    this.chargedParts = 0,
    this.createdAt,
    this.sentAt,
    this.deliveredAt,
    this.canResend = false,
    this.isResend = false,
    this.initiatedByName,
    this.relatedEntityName,
  });

  factory SmsLog.fromJson(Map<String, dynamic> json) => SmsLog(
    id: looseInt(json['id']) ?? 0,
    status: SmsLogStatus.parse(json['status']) ?? SmsLogStatus.queued,
    text: trimmedString(json['text']),
    phoneNumber: trimmedString(json['phoneNumber']),
    event: SmsEventType.parse(json['eventType']),
    source: SmsSource.parse(json['source']),
    recipientType: SmsRecipientType.parse(json['recipientType']),
    recipientName: nonEmptyString(json['recipientName']),
    studentId: looseInt(json['studentId']),
    campaignId: looseInt(json['campaignId']),
    skipReason: SmsSkipReason.parse(json['skipReason']),
    deliveryStatus: SmsDeliveryStatus.parse(json['deliveryStatus']),
    parts: looseInt(json['parts']) ?? 0,
    chargedParts: looseInt(json['chargedParts']) ?? 0,
    createdAt: parseDate(json['createdAt']),
    sentAt: parseDate(json['sentAt']),
    deliveredAt: parseDate(json['deliveredAt']),
    canResend: json['canResend'] == true,
    isResend: json['resendOfLogId'] != null,
    initiatedByName: nonEmptyString(json['initiatedByName']),
    relatedEntityName: nonEmptyString(json['relatedEntityName']),
  );

  final int id;
  final SmsLogStatus status;
  final String text;

  /// Empty when the person has no number.
  final String phoneNumber;
  final SmsEventType? event;
  final SmsSource? source;
  final SmsRecipientType? recipientType;
  final String? recipientName;

  /// The student the SMS is about (a parent's SMS too): opens the student's card.
  final int? studentId;
  final int? campaignId;
  final SmsSkipReason? skipReason;
  final SmsDeliveryStatus? deliveryStatus;
  final int parts;

  /// How many SMS the branch's balance paid for it.
  final int chargedParts;
  final DateTime? createdAt;
  final DateTime? sentAt;
  final DateTime? deliveredAt;

  /// The server allows "Send again" (`canResend`, `api/sms-monitoring.md`).
  final bool canResend;

  /// This SMS is itself a resend of another one.
  final bool isResend;

  /// Only in the details: who sent it by hand, and what it is about (a group, a task).
  final String? initiatedByName;
  final String? relatedEntityName;
}
