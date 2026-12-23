import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_counters.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_balance_line.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_item.dart';

/// The period in numbers (sent, delivered, not sent) and the branch's SMS balance. For "all time" the
/// server counts the last 30 days, and the card says so. Nothing while it loads or fails: the log
/// below is what matters.
class SmsSummaryCard extends ConsumerWidget {
  const SmsSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final SmsSummary? summary = ref.watch(smsSummaryProvider).value;
    if (summary == null) return const SizedBox.shrink();
    final totals = summary.totals;
    final balance = summary.balance;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: InfoItem(
                  label: l10n.smsSummarySent,
                  value: '${totals.sent}',
                ),
              ),
              Expanded(
                child: InfoItem(
                  label: l10n.smsSummaryDelivered,
                  value: '${totals.delivered}',
                ),
              ),
              Expanded(
                child: InfoItem(
                  label: l10n.smsSummaryNotSent,
                  value: '${totals.notSent}',
                ),
              ),
            ],
          ),
          if (ref.watch(smsPeriodProvider) == null) ...[
            const SizedBox(height: AppSpacing.s1),
            Text(
              l10n.smsSummaryLast30,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (balance != null) ...[
            const SizedBox(height: AppSpacing.s2),
            SmsBalanceLine(
              balance: balance,
              blocked: summary.isBalanceOut ? totals.blocked : 0,
            ),
          ],
        ],
      ),
    );
  }
}
