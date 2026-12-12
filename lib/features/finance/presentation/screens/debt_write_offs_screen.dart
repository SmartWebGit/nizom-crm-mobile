import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/debt_write_off.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/debt_write_offs_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/debt_write_off_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_period_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

const _skeletonWriteOff = DebtWriteOff(
  id: 0,
  studentName: 'Student Full Name',
  groupName: 'English A1',
  month: 12,
  year: 2026,
  amount: 450,
  reason: 'Moved to another group the next day',
);

/// "Forgiven debts": every month forgiven in the branch, newest first, with why and by whom; a
/// row opens the student. Forgiving itself is on the student's card ("⋯").
class DebtWriteOffsScreen extends ConsumerWidget {
  const DebtWriteOffsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.debtWriteOffsTitle),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.s2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FinancePeriodChip(
                value: ref.watch(debtWriteOffsPeriodProvider),
                allTime: true,
                onChanged: ref.read(debtWriteOffsPeriodProvider.notifier).set,
              ),
            ),
          ),
          Expanded(
            child: PagedListView<DebtWriteOff>(
              value: ref.watch(debtWriteOffsProvider),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.s3,
                AppSpacing.screenH,
                AppSpacing.s5,
              ),
              separatorHeight: AppSpacing.s1h,
              emptyMessage: l10n.debtWriteOffsEmpty,
              placeholder: _skeletonWriteOff,
              onRefresh: () => ref.refresh(debtWriteOffsProvider.future),
              onLoadMore: () =>
                  ref.read(debtWriteOffsProvider.notifier).loadMore(),
              itemBuilder: (context, writeOff) {
                final studentId = writeOff.studentId;
                return DebtWriteOffRow(
                  writeOff: writeOff,
                  onTap: studentId == null
                      ? null
                      : () => context.push(AppRoutes.studentCard(studentId)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
