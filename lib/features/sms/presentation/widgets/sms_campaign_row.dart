import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One campaign: to whom, when, the text, its status and how far it went.
class SmsCampaignRow extends StatelessWidget {
  const SmsCampaignRow({super.key, required this.campaign, this.onTap});

  final SmsCampaign campaign;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final counters = campaign.counters;
    final scheduled = campaign.status == SmsCampaignStatus.scheduled;
    final done = counters.total - counters.queued;
    return AppTile(
      title: campaign.audienceType?.label(l10n) ?? l10n.smsCampaignTitle,
      subtitle: [
        [
          if (scheduled)
            l10n.smsCampaignScheduledFor(formatDateTime(campaign.scheduledAt))
          else
            formatDateTime(campaign.createdAt),
          ?campaign.initiatedByName,
        ].join(' · '),
        campaign.text,
      ].join('\n'),
      subtitleMaxLines: 3,
      bottom: Wrap(
        spacing: AppSpacing.s1h,
        runSpacing: AppSpacing.s1h,
        children: [
          StatusBadge(
            label: campaign.status.label(l10n),
            tone: campaign.status.tone,
          ),
          if (!scheduled && counters.total > 0)
            StatusBadge(label: l10n.smsCampaignProgress(done, counters.total)),
        ],
      ),
      onTap: onTap,
    );
  }
}
