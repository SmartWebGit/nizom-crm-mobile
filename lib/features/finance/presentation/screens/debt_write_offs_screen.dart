import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/debt_write_off.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/debt_write_offs_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/debt_write_off_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/debt_write_offs_filters_bar.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/write_off_details_sheet.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_list_screen.dart';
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

/// "Forgiven debts": every month forgiven in the branch, newest first, with why and by whom. A row
/// opens its details, which lead to the student and the group and narrow the journal to one of
/// them. Forgiving itself is on the student's card ("⋯").
///
/// A money screen opens it for its own days ([initialPeriod]).
class DebtWriteOffsScreen extends ConsumerStatefulWidget {
  const DebtWriteOffsScreen({super.key, this.initialPeriod});

  final FinancePeriod? initialPeriod;

  @override
  ConsumerState<DebtWriteOffsScreen> createState() =>
      _DebtWriteOffsScreenState();
}

class _DebtWriteOffsScreenState extends ConsumerState<DebtWriteOffsScreen> {
  /// Off for the first frame when the link names a period: a provider may not change while the
  /// tree is being built, and until then the whole journal would be asked for in vain.
  late bool _periodSet = widget.initialPeriod == null;

  @override
  void initState() {
    super.initState();
    final period = widget.initialPeriod;
    if (period == null) return;
    // Held by the screen: with no list on it yet, the period would be dropped as soon as it is set.
    ref.listenManual(debtWriteOffsPeriodProvider, (_, _) {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(debtWriteOffsPeriodProvider.notifier).set(period);
      setState(() => _periodSet = true);
    });
  }

  Future<void> _open(DebtWriteOff writeOff) async {
    final narrowing = await WriteOffDetailsSheet.show(context, writeOff);
    if (narrowing == null || !mounted) return;
    switch (narrowing) {
      case WriteOffNarrowing.student:
        final id = writeOff.studentId;
        if (id == null) return;
        ref.read(debtWriteOffsStudentProvider.notifier).set((
          id: id,
          name: writeOff.studentName,
        ));
      case WriteOffNarrowing.group:
        final cohort = writeOff.clusterGroupId;
        final id = cohort ?? writeOff.groupId;
        if (id == null) return;
        ref.read(debtWriteOffsGroupProvider.notifier).set((
          id: id,
          isCluster: cohort != null,
          name: writeOff.groupName ?? context.l10n.filterGroup,
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_periodSet) return const Scaffold();
    final l10n = context.l10n;
    return AppListScreen(
      title: l10n.debtWriteOffsTitle,
      actions: [
        if (can(ref.watch(currentRoleProvider), AppAction.financeExport))
          ExcelShareButton(load: ref.read(exportDebtWriteOffsProvider)),
      ],
      filters: const DebtWriteOffsFiltersBar(),
      list: PagedListView<DebtWriteOff>(
        value: ref.watch(debtWriteOffsProvider),
        padding: AppListScreen.listPadding,
        separatorHeight: AppSpacing.s1h,
        emptyMessage: l10n.debtWriteOffsEmpty,
        placeholder: _skeletonWriteOff,
        onRefresh: () => ref.refresh(debtWriteOffsProvider.future),
        onLoadMore: () => ref.read(debtWriteOffsProvider.notifier).loadMore(),
        itemKey: (item) => item.id,
        itemBuilder: (context, writeOff) =>
            DebtWriteOffRow(writeOff: writeOff, onTap: () => _open(writeOff)),
      ),
    );
  }
}
