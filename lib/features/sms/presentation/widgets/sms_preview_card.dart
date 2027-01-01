import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_preview.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_issue_notes.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_note.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_sample_list.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_item.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// "Summary" of the campaign before it goes: who gets it, who is left out, what it costs and the
/// balance after, what stops it, and how the first recipients will see the text.
class SmsPreviewCard extends StatelessWidget {
  const SmsPreviewCard({
    super.key,
    required this.preview,
    required this.failed,
    required this.onSendAt,
  });

  /// The last preview; `null` while the first one loads or after it failed.
  final SmsCampaignPreview? preview;
  final bool failed;

  /// "Send at 08:00" when it is quiet hours now; `null` while sending or read-only.
  final ValueChanged<DateTime>? onSendAt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final preview = this.preview;
    if (preview == null) {
      return failed
          ? SmsNote(
              icon: LucideIcons.cloudOff,
              tone: AppTone.error,
              text: l10n.smsComposePreviewError,
            )
          : const SkeletonBox(height: 120);
    }
    final after = preview.balanceAfter;
    final quietEnds = preview.quietHoursEndsAt;
    final skipped = preview.skippedNoPhone + preview.skippedInvalidPhone;
    final excluded = preview.excludedDuplicates + preview.excludedInactive;
    const gap = SizedBox(height: AppSpacing.s2);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.smsComposeSummary, style: theme.textTheme.titleSmall),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: InfoItem(
                  label: l10n.smsComposeRecipients,
                  value: '${preview.recipients}',
                ),
              ),
              Expanded(
                child: InfoItem(
                  label: l10n.smsComposeCost,
                  value: preview.chargesCenterBalance
                      ? l10n.smsComposeCostValue(
                          preview.totalParts,
                          preview.maxPartsPerRecipient,
                        )
                      : l10n.smsComposeFree,
                ),
              ),
            ],
          ),
          if (after != null) ...[
            gap,
            InfoItem(
              label: l10n.smsComposeBalance,
              value: l10n.smsComposeBalanceValue(preview.centerBalance!, after),
            ),
          ],
          if (skipped > 0) ...[
            gap,
            Text(
              l10n.smsComposeSkipped(
                preview.skippedNoPhone,
                preview.skippedInvalidPhone,
              ),
              style: muted,
            ),
          ],
          if (excluded > 0) ...[
            gap,
            Text(
              l10n.smsComposeExcluded(
                preview.excludedDuplicates,
                preview.excludedInactive,
              ),
              style: muted,
            ),
          ],
          SmsIssueNotes(
            preview: preview,
            fields: const {'balance', 'limits', 'provider'},
          ),
          if (quietEnds != null) ...[
            gap,
            AppButton(
              label: l10n.smsComposeQuietSuggest(formatDateTime(quietEnds)),
              icon: LucideIcons.clock,
              variant: AppButtonVariant.outline,
              size: AppButtonSize.medium,
              onPressed: onSendAt == null ? null : () => onSendAt!(quietEnds),
            ),
          ],
          if (preview.sample.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s3),
            SmsSampleList(samples: preview.sample),
          ],
        ],
      ),
    );
  }
}
