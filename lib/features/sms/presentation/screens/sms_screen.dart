import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_period_chip.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_draft.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_tab.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_balance_tab.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_campaign_sheet.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_campaigns_tab.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_limits_sheet.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_log_tab.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_note.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_summary_card.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_summary_tab.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';

/// "SMS and campaigns": every SMS with filters, the campaigns, the period in figures and the balance
/// with its movements; a new campaign and the limits on top. A SuperAdmin sees every branch and picks
/// one to send.
class SmsScreen extends ConsumerStatefulWidget {
  const SmsScreen({super.key, this.initialTab});

  /// The tab a link opens (the notification about a low balance).
  final SmsTab? initialTab;

  @override
  ConsumerState<SmsScreen> createState() => _SmsScreenState();
}

class _SmsScreenState extends ConsumerState<SmsScreen> {
  late SmsTab _tab = widget.initialTab ?? SmsTab.log;
  bool _openingLimits = false;

  Future<void> _openLimits() async {
    if (_openingLimits) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    _openingLimits = true;
    try {
      final settings = await ref.read(smsCampaignSettingsProvider.future);
      if (mounted) await SmsLimitsSheet.show(context, settings);
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
    } finally {
      _openingLimits = false;
    }
  }

  void _onCampaignAction(SmsCampaign campaign, SmsCampaignSheetAction action) {
    switch (action) {
      case SmsCampaignSheetAction.showSms:
        final notifier = ref.read(smsLogFilterProvider.notifier);
        notifier.set(
          ref
              .read(smsLogFilterProvider)
              .copyWith(campaignId: () => campaign.id),
        );
        setState(() => _tab = SmsTab.log);
      case SmsCampaignSheetAction.repeat:
        context.push(
          AppRoutes.smsNew,
          extra: SmsCampaignDraft.repeat(campaign),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasBranch = ref.watch(effectiveCenterIdProvider) != null;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.smsTitle),
        actions: [
          if (hasBranch) ...[
            AppIconButton(
              icon: LucideIcons.slidersHorizontal,
              tooltip: l10n.smsLimitsTitle,
              onPressed: _openLimits,
            ),
            const SizedBox(width: AppSpacing.s2),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: AppIconButton(
                icon: LucideIcons.plus,
                tooltip: l10n.smsNewCampaign,
                variant: AppIconButtonVariant.primary,
                onPressed: () => context.push(AppRoutes.smsNew),
              ),
            ),
          ],
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.s2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FinancePeriodChip(
                    value: ref.watch(smsPeriodProvider),
                    allTime: true,
                    onChanged: ref.read(smsPeriodProvider.notifier).set,
                  ),
                ),
                if (!hasBranch) ...[
                  const SizedBox(height: AppSpacing.s2),
                  SmsNote(
                    icon: LucideIcons.building2,
                    tone: AppTone.info,
                    text: l10n.smsPickBranch,
                  ),
                ],
                if (_tab.hasFigures) ...[
                  const SizedBox(height: AppSpacing.s2),
                  const SmsSummaryCard(),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenH,
              ),
              child: FolderTabs<SmsTab>(
                expand: true,
                selected: _tab,
                onChanged: (tab) => setState(() => _tab = tab),
                tabs: [
                  FolderTab(value: SmsTab.log, label: l10n.smsTabLog),
                  FolderTab(
                    value: SmsTab.campaigns,
                    label: l10n.smsTabCampaigns,
                  ),
                  FolderTab(value: SmsTab.summary, label: l10n.smsTabSummary),
                  FolderTab(value: SmsTab.balance, label: l10n.smsTabBalance),
                ],
                child: switch (_tab) {
                  SmsTab.log => const SmsLogTab(),
                  SmsTab.campaigns => SmsCampaignsTab(
                    onAction: _onCampaignAction,
                  ),
                  SmsTab.summary => const SmsSummaryTab(),
                  SmsTab.balance => const SmsBalanceTab(),
                },
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
        ],
      ),
    );
  }
}
