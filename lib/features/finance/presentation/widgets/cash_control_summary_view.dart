import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/cash_tab.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_control_summary_body.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// The "Summary" tab of the cash control: everyone's totals, what needs a look, then each cashier.
class CashControlSummaryView extends ConsumerWidget {
  const CashControlSummaryView({
    super.key,
    required this.onOpenTab,
    required this.onOpenWithoutReceipt,
  });

  final ValueChanged<CashTab> onOpenTab;
  final ValueChanged<int> onOpenWithoutReceipt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppRefresh(
      onRefresh: () => ref.refresh(cashControlSummaryProvider.future),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s2,
          0,
          AppSpacing.s2,
          AppSpacing.s4,
        ),
        children: [
          AsyncBlock<CashControlSummary>(
            value: ref.watch(cashControlSummaryProvider),
            onRetry: () => ref.invalidate(cashControlSummaryProvider),
            loading: const Padding(
              padding: EdgeInsets.only(top: AppSpacing.s4),
              child: SkeletonBox(height: 200),
            ),
            data: (summary) => CashControlSummaryBody(
              summary: summary,
              onOpenTab: onOpenTab,
              onOpenWithoutReceipt: onOpenWithoutReceipt,
            ),
          ),
        ],
      ),
    );
  }
}
