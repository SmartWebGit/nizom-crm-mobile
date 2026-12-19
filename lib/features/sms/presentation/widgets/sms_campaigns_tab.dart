import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_counters.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_campaign_filters.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_campaign_row.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_campaign_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

const _skeletonCampaign = SmsCampaign(
  id: 0,
  status: SmsCampaignStatus.completed,
  text: 'Hello! There are no lessons tomorrow.',
  counters: SmsCounters(total: 24, sent: 24),
  audienceType: SmsAudienceType.groups,
  initiatedByName: 'Manager Name',
);

/// The campaigns tab; a row opens the campaign, whose sheet may ask for its SMS or a repeat.
class SmsCampaignsTab extends ConsumerWidget {
  const SmsCampaignsTab({super.key, required this.onAction});

  final void Function(SmsCampaign campaign, SmsCampaignSheetAction action)
  onAction;

  Future<void> _open(BuildContext context, SmsCampaign campaign) async {
    final action = await SmsCampaignSheet.show(context, campaign);
    if (action != null) onAction(campaign, action);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: AppSpacing.s2),
          child: SmsCampaignFilters(),
        ),
        Expanded(
          child: PagedListView<SmsCampaign>(
            value: ref.watch(smsCampaignsProvider),
            padding: const EdgeInsets.all(AppSpacing.s2),
            separatorHeight: AppSpacing.s1h,
            framedEmpty: false,
            emptyMessage: l10n.smsCampaignsEmpty,
            placeholder: _skeletonCampaign,
            onRefresh: () => ref.refresh(smsCampaignsProvider.future),
            onLoadMore: () =>
                ref.read(smsCampaignsProvider.notifier).loadMore(),
            itemKey: (item) => item.id,
            itemBuilder: (context, campaign) => SmsCampaignRow(
              campaign: campaign,
              onTap: () => _open(context, campaign),
            ),
          ),
        ),
      ],
    );
  }
}
