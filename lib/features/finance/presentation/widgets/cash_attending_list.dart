import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_issues_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_attending_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_attending_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_tab_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

const _skeletonAttending = AttendingNotPaying(
  studentName: 'Student Full Name',
  groupName: 'English A1',
  attendedLessons: 4,
  unpaidLessons: 2,
);

/// The "Not paying" tab of the cash control: who goes to the lessons while the days are not paid.
class CashAttendingList extends ConsumerWidget {
  const CashAttendingList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CashTabHint(text: l10n.cashAttendingHint),
        Expanded(
          child: PagedListView<AttendingNotPaying>(
            value: ref.watch(cashAttendingProvider),
            padding: const EdgeInsets.all(AppSpacing.s2),
            separatorHeight: AppSpacing.s1h,
            framedEmpty: false,
            emptyMessage: l10n.cashAttendingEmpty,
            placeholder: _skeletonAttending,
            onRefresh: () {
              ref.invalidate(cashControlSummaryProvider);
              return ref.refresh(cashAttendingProvider.future);
            },
            onLoadMore: () =>
                ref.read(cashAttendingProvider.notifier).loadMore(),
            itemBuilder: (context, row) => CashAttendingRow(
              row: row,
              onTap: () => CashAttendingSheet.show(context, row),
            ),
          ),
        ),
      ],
    );
  }
}
