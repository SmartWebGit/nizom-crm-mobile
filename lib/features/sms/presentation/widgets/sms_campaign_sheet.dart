import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_item.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// What the SMS screen does after the campaign's sheet closes.
enum SmsCampaignSheetAction { showSms, repeat }

/// One campaign in full: to whom, the text, the numbers; its SMS, "Repeat" and "Cancel" while it
/// waits or goes.
class SmsCampaignSheet extends ConsumerStatefulWidget {
  const SmsCampaignSheet({super.key, required this.campaign});

  final SmsCampaign campaign;

  static Future<SmsCampaignSheetAction?> show(
    BuildContext context,
    SmsCampaign campaign,
  ) => showAppSheet<SmsCampaignSheetAction>(
    context,
    guarded: true,
    builder: (_) => SmsCampaignSheet(campaign: campaign),
  );

  @override
  ConsumerState<SmsCampaignSheet> createState() => _SmsCampaignSheetState();
}

class _SmsCampaignSheetState extends ConsumerState<SmsCampaignSheet> {
  bool _busy = false;

  Future<void> _cancel() async {
    if (_busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final sure = await showConfirmDialog(
      context,
      title: l10n.smsCampaignCancelTitle,
      message: l10n.smsCampaignCancelMessage,
      confirmLabel: l10n.smsCampaignCancel,
      cancelLabel: l10n.smsCampaignKeep,
      danger: true,
    );
    if (!sure || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(smsActionsProvider).cancelCampaign(widget.campaign.id);
      messenger.showSuccess(
        l10n.smsCampaignCancelled,
        event: ToastEvent.removed,
      );
      if (mounted) navigator.pop();
    } on Object catch (error) {
      messenger.showError(
        formReasonMessage(l10n, error, fallback: l10n.smsCampaignCancelError),
      );
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final campaign = widget.campaign;
    final counters = campaign.counters;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final audience = [
      ?campaign.audienceType?.label(l10n),
      if (campaign.audienceType?.hasStudents ?? false)
        ?campaign.audienceRecipients?.label(l10n),
    ].join(' · ');
    final names = [...campaign.audienceNames, ...campaign.phoneNumbers];
    final by = campaign.initiatedByName;
    final cancelledBy = campaign.cancelledByName;
    const gap = SizedBox(height: AppSpacing.s3);
    const buttonGap = SizedBox(height: AppSpacing.s2);
    return PopScope(
      canPop: !_busy,
      child: AppSheetFrame(
        title: l10n.smsCampaignTitle,
        subtitle: campaign.status.label(l10n),
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton(
              label: l10n.smsCampaignShowSms,
              variant: AppButtonVariant.outline,
              icon: LucideIcons.list,
              onPressed: _busy
                  ? null
                  : () =>
                        Navigator.of(context)
                            .pop(SmsCampaignSheetAction.showSms),
            ),
            buttonGap,
            AppButton(
              label: l10n.smsCampaignRepeat,
              variant: AppButtonVariant.outline,
              icon: LucideIcons.repeat,
              locked: isReadOnly,
              onPressed: _busy
                  ? null
                  : () =>
                        Navigator.of(context)
                            .pop(SmsCampaignSheetAction.repeat),
            ),
            if (campaign.status.canCancel) ...[
              buttonGap,
              AppButton(
                label: l10n.smsCampaignCancel,
                variant: AppButtonVariant.dangerOutline,
                loading: _busy,
                locked: isReadOnly,
                onPressed: _busy ? null : _cancel,
              ),
            ],
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InfoItem(label: l10n.smsCampaignAudience, value: audience),
            if (names.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s1),
              Text(
                names.join(', '),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            gap,
            InfoItem(label: l10n.smsLogText, value: campaign.text),
            gap,
            Row(
              children: [
                Expanded(
                  child: InfoItem(
                    label: l10n.smsCampaignRecipients,
                    value: '${campaign.totalRecipients}',
                  ),
                ),
                Expanded(
                  child: InfoItem(
                    label: l10n.smsSummarySent,
                    value: '${counters.sent}',
                  ),
                ),
                Expanded(
                  child: InfoItem(
                    label: l10n.smsSummaryNotSent,
                    value: '${counters.notSent}',
                  ),
                ),
              ],
            ),
            gap,
            InfoItem(
              label: campaign.status == SmsCampaignStatus.scheduled
                  ? l10n.smsComposeLater
                  : l10n.smsLogCreated,
              value: formatDateTime(
                campaign.status == SmsCampaignStatus.scheduled
                    ? campaign.scheduledAt
                    : campaign.createdAt,
              ),
            ),
            if (by != null) ...[
              gap,
              InfoItem(label: l10n.smsCampaignBy, value: by),
            ],
            if (cancelledBy != null) ...[
              gap,
              Text(l10n.smsCampaignCancelledBy(cancelledBy)),
            ],
          ],
        ),
      ),
    );
  }
}
