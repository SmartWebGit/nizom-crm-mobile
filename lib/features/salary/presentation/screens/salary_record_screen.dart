import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_block_skeleton.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_payout_card.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_record_actions.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_record_header.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_record_more_button.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_record_notices.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_record_tabs.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/read_only_banner.dart';

/// A person's pay for a month (the web's payslip window): who, the sum to pay, what stands in the
/// way, then folder tabs with how it adds up, the teacher's groups and the history. The next step
/// (count, approve, pay) is pinned at the bottom, the rarer ones are in "⋯".
class SalaryRecordScreen extends ConsumerWidget {
  const SalaryRecordScreen({super.key, required this.recordId});

  final int recordId;

  Future<void> _refresh(WidgetRef ref) async {
    try {
      final _ = await ref.refresh(payrollRecordProvider(recordId).future);
    } on Object {
      // The screen shows the error with "Retry"; the pull gesture just ends.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final value = ref.watch(payrollRecordProvider(recordId));
    final loaded = value.value;
    final role = ref.watch(currentRoleProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.salaryRecordTitle),
        actions: [if (loaded != null) SalaryRecordMoreButton(record: loaded)],
      ),
      // No bar at all when nothing is left to do: an empty one would still take the bottom inset.
      bottomNavigationBar:
          loaded != null && SalaryRecordActions.hasStep(loaded, role)
          ? SalaryRecordActions(record: loaded)
          : null,
      body: AsyncValueView<PayrollRecord>(
        value: value,
        onRetry: () => ref.invalidate(payrollRecordProvider(recordId)),
        loading: ListView(
          padding: context.screenPadding,
          children: const [
            ProfileBlockSkeleton(lines: 2),
            SizedBox(height: AppSpacing.s4),
            ProfileBlockSkeleton(lines: 4),
          ],
        ),
        data: (record) => AppRefresh(
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: context.screenPadding,
            children: [
              if (ref.watch(isReadOnlyProvider)) ...[
                const ReadOnlyBanner(),
                const SizedBox(height: AppSpacing.s3),
              ],
              SalaryRecordHeader(record: record),
              const SizedBox(height: AppSpacing.s2),
              SalaryPayoutCard(
                netAmount: record.netAmount,
                roundedNetAmount: record.roundedNetAmount,
                caption: salaryPayoutCaption(
                  l10n,
                  approvedDate: record.approvedDate,
                  paidDate: record.paidDate,
                  method: record.paymentMethod,
                ),
              ),
              SalaryRecordNotices(record: record),
              const SizedBox(height: AppSpacing.s4),
              SalaryRecordTabs(record: record),
            ],
          ),
        ),
      ),
    );
  }
}
