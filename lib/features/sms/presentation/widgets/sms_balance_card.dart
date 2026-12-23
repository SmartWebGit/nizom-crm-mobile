import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_counters.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_note.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// How many SMS the branch has left, for how long that is, and what the answer is counted from (the
/// web's balance forecast).
class SmsBalanceCard extends StatelessWidget {
  const SmsBalanceCard({super.key, required this.balance});

  final SmsBalance balance;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final days = balance.estimatedDaysLeft;
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                l10n.smsBalanceCount(balance.balance),
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: Text(
                  days == null
                      ? l10n.smsBalanceNoUsage
                      : l10n.smsSummaryDaysLeft(days),
                  style: quiet,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(
            [
              '${l10n.smsBalanceAverage}: '
                  '${formatScore(balance.averageDailyUsage)}',
              '${l10n.smsBalanceThreshold}: ${balance.lowThreshold}',
            ].join(' · '),
            style: quiet,
          ),
          if (balance.isLow) ...[
            const SizedBox(height: AppSpacing.s2),
            SmsNote(icon: LucideIcons.triangleAlert, text: l10n.smsSummaryLow),
          ],
        ],
      ),
    );
  }
}
