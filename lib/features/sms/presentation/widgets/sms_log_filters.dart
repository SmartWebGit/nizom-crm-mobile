import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

/// The log's filters in one row that scrolls sideways: status, delivery, source, event, and the
/// campaign when the log was opened from one.
class SmsLogFilters extends ConsumerWidget {
  const SmsLogFilters({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(smsLogFilterProvider);
    final notifier = ref.read(smsLogFilterProvider.notifier);
    final campaignId = filter.campaignId;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: Row(
        spacing: AppSpacing.s2,
        children: [
          if (campaignId != null)
            FilterOptionChip<int>(
              title: l10n.smsFilterCampaign,
              value: campaignId,
              options: [
                FilterOption(value: campaignId, label: l10n.smsFilterCampaign),
              ],
              onChanged: (_) =>
                  notifier.set(filter.copyWith(campaignId: () => null)),
            ),
          FilterOptionChip<SmsLogStatus>(
            title: l10n.smsFilterStatus,
            value: filter.status,
            options: [
              for (final status in SmsLogStatus.values)
                FilterOption(value: status, label: status.label(l10n)),
            ],
            onChanged: (value) =>
                notifier.set(filter.copyWith(status: () => value)),
          ),
          FilterOptionChip<SmsDeliveryStatus>(
            title: l10n.smsFilterDelivery,
            value: filter.delivery,
            options: [
              for (final status in SmsDeliveryStatus.values)
                FilterOption(value: status, label: status.label(l10n)),
            ],
            onChanged: (value) =>
                notifier.set(filter.copyWith(delivery: () => value)),
          ),
          FilterOptionChip<SmsSource>(
            title: l10n.smsFilterSource,
            value: filter.source,
            options: [
              for (final source in SmsSource.values)
                FilterOption(value: source, label: source.label(l10n)),
            ],
            onChanged: (value) =>
                notifier.set(filter.copyWith(source: () => value)),
          ),
          FilterOptionChip<SmsEventType>(
            title: l10n.smsFilterEvent,
            value: filter.event,
            options: [
              for (final event in SmsEventType.values)
                FilterOption(value: event, label: event.label(l10n)),
            ],
            onChanged: (value) =>
                notifier.set(filter.copyWith(event: () => value)),
          ),
        ],
      ),
    );
  }
}
