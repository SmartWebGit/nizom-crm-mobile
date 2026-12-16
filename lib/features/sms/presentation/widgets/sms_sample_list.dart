import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_preview.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// "How the recipients will see it": the first three recipients with their own text, and who of
/// them gets nothing (no number or a wrong one).
class SmsSampleList extends StatelessWidget {
  const SmsSampleList({super.key, required this.samples});

  final List<SmsPreviewSample> samples;

  static const _shown = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.smsComposeSamples),
        for (final sample in samples.take(_shown)) ...[
          const SizedBox(height: AppSpacing.s2),
          Text(
            sample.name.isEmpty ? sample.phoneNumber : sample.name,
            style: theme.textTheme.labelLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (sample.skipReason != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(
                tone: AppTone.warning,
                label: sample.skipReason == SmsSkipReason.noPhone
                    ? l10n.smsComposeSkipNoPhone
                    : l10n.smsComposeSkipInvalid,
              ),
            )
          else if (sample.text.isNotEmpty)
            Text(
              sample.text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ],
    );
  }
}
