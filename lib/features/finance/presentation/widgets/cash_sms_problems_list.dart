import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_issues_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_sms_problem_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_tab_hint.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_log_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

const _skeletonProblem = SmsProblem(
  smsLogId: 0,
  recipientName: 'Parent: Student Full Name',
  phoneNumber: '992900000000',
  status: 4,
  skipReason: 0,
);

/// The "SMS missed" tab of the cash control: payment SMS the client did not get, and why.
class CashSmsProblemsList extends ConsumerWidget {
  const CashSmsProblemsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CashTabHint(text: l10n.cashSmsHint),
        Expanded(
          child: PagedListView<SmsProblem>(
            value: ref.watch(cashSmsProblemsProvider),
            padding: const EdgeInsets.all(AppSpacing.s2),
            separatorHeight: AppSpacing.s1h,
            framedEmpty: false,
            emptyMessage: l10n.cashSmsEmpty,
            placeholder: _skeletonProblem,
            onRefresh: () {
              ref.invalidate(cashControlSummaryProvider);
              return ref.refresh(cashSmsProblemsProvider.future);
            },
            onLoadMore: () =>
                ref.read(cashSmsProblemsProvider.notifier).loadMore(),
            // The SMS itself: its text, who it was for, "Send again" and the student's card.
            itemBuilder: (context, problem) => CashSmsProblemRow(
              problem: problem,
              onTap: () => SmsLogSheet.showById(context, problem.smsLogId),
            ),
          ),
        ),
      ],
    );
  }
}
