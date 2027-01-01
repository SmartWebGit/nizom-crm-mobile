import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_issues_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_phone_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_suspicious_phone_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// The "Numbers" tab of the cash control: the suspicious phone numbers, with no pages.
class CashSuspiciousPhonesList extends ConsumerWidget {
  const CashSuspiciousPhonesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppRefresh(
      onRefresh: () {
        ref.invalidate(cashControlSummaryProvider);
        return ref.refresh(cashSuspiciousPhonesProvider.future);
      },
      child: AsyncValueView<List<SuspiciousPhone>>(
        value: ref.watch(cashSuspiciousPhonesProvider),
        onRetry: () => ref.invalidate(cashSuspiciousPhonesProvider),
        loading: const SkeletonTileList(itemCount: 4),
        data: (phones) => phones.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.s2),
                children: [
                  EmptyState(message: l10n.cashPhonesEmpty, framed: false),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.s2),
                itemCount: phones.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.s1h),
                itemBuilder: (context, index) => CashSuspiciousPhoneRow(
                  phone: phones[index],
                  onTap: () => CashPhoneSheet.show(context, phones[index]),
                ),
              ),
      ),
    );
  }
}
