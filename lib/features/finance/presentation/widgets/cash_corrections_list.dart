import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_correction_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

const _skeletonCorrection = CashCorrection(
  accountLogId: 0,
  kind: CashCorrectionKind.reversal,
  amount: -500,
  studentName: 'Student Full Name',
  reason: 'Cashier mistake',
);

/// The "Cancellations" tab of the cash control: every cancellation, refund and correction, why.
class CashCorrectionsList extends ConsumerWidget {
  const CashCorrectionsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PagedListView<CashCorrection>(
      value: ref.watch(cashCorrectionsProvider),
      padding: const EdgeInsets.all(AppSpacing.s2),
      separatorHeight: AppSpacing.s1h,
      framedEmpty: false,
      emptyMessage: context.l10n.cashCorrectionsEmpty,
      placeholder: _skeletonCorrection,
      onRefresh: () => ref.refresh(cashCorrectionsProvider.future),
      onLoadMore: () => ref.read(cashCorrectionsProvider.notifier).loadMore(),
      itemBuilder: (context, correction) {
        final studentId = correction.studentId;
        return CashCorrectionRow(
          correction: correction,
          onTap: studentId == null
              ? null
              : () => context.push(AppRoutes.studentCard(studentId)),
        );
      },
    );
  }
}
