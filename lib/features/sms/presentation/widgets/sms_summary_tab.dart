import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_counters.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_summary_body.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// The "Summary" tab of the SMS screen: loads the period's figures, pull to refresh.
class SmsSummaryTab extends ConsumerWidget {
  const SmsSummaryTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppRefresh(
      onRefresh: () => ref.refresh(smsSummaryProvider.future),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s2,
          AppSpacing.s3,
          AppSpacing.s2,
          AppSpacing.s4,
        ),
        children: [
          AsyncBlock<SmsSummary>(
            value: ref.watch(smsSummaryProvider),
            onRetry: () => ref.invalidate(smsSummaryProvider),
            loading: const Column(
              children: [
                SkeletonBox(height: 200),
                SizedBox(height: AppSpacing.s3),
                SkeletonBox(height: 200),
              ],
            ),
            data: (summary) => SmsSummaryBody(
              summary: summary,
              periodTitle: ref.watch(smsPeriodProvider) == null
                  ? l10n.smsSummaryLast30
                  : l10n.smsSummaryPeriod,
            ),
          ),
        ],
      ),
    );
  }
}
