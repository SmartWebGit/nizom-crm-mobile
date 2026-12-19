import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

/// The campaigns' filters in one row that scrolls sideways: status and source, as the web's.
/// A campaign is started by hand (chosen students, a list of numbers) or in bulk (a whole
/// audience), so only those two sources are offered.
class SmsCampaignFilters extends ConsumerWidget {
  const SmsCampaignFilters({super.key});

  static const _sources = [SmsSource.manual, SmsSource.bulk];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
      child: Row(
        spacing: AppSpacing.s2,
        children: [
          FilterOptionChip<SmsCampaignStatus>(
            title: l10n.smsFilterStatus,
            value: ref.watch(smsCampaignStatusProvider),
            options: [
              for (final status in SmsCampaignStatus.values)
                FilterOption(value: status, label: status.label(l10n)),
            ],
            onChanged: ref.read(smsCampaignStatusProvider.notifier).set,
          ),
          FilterOptionChip<SmsSource>(
            title: l10n.smsFilterSource,
            value: ref.watch(smsCampaignSourceProvider),
            options: [
              for (final source in _sources)
                FilterOption(value: source, label: source.label(l10n)),
            ],
            onChanged: ref.read(smsCampaignSourceProvider.notifier).set,
          ),
        ],
      ),
    );
  }
}
