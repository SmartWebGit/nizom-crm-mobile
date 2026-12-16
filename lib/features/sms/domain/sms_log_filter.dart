import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';

/// The filters above the SMS log; the period is shared with the campaigns and the summary.
class SmsLogFilter {
  const SmsLogFilter({
    this.status,
    this.delivery,
    this.source,
    this.event,
    this.search = '',
    this.campaignId,
  });

  final SmsLogStatus? status;
  final SmsDeliveryStatus? delivery;
  final SmsSource? source;
  final SmsEventType? event;
  final String search;

  /// Only the SMS of one campaign (from the campaign's sheet).
  final int? campaignId;

  SmsLogFilter copyWith({
    SmsLogStatus? Function()? status,
    SmsDeliveryStatus? Function()? delivery,
    SmsSource? Function()? source,
    SmsEventType? Function()? event,
    String? search,
    int? Function()? campaignId,
  }) => SmsLogFilter(
    status: status != null ? status() : this.status,
    delivery: delivery != null ? delivery() : this.delivery,
    source: source != null ? source() : this.source,
    event: event != null ? event() : this.event,
    search: search ?? this.search,
    campaignId: campaignId != null ? campaignId() : this.campaignId,
  );
}
