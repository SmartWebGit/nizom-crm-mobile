import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_balance_movement.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_counters.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_balance_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_labels.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_balance_card.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_log_sheet.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_movement_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

const _skeletonMovement = SmsBalanceMovement(
  id: 0,
  delta: -2,
  type: SmsLedgerType.send,
  comment: 'SMS to a student',
);

/// The "Balance" tab of the SMS screen: what is left and for how long, then what was added to the
/// balance and taken from it; a charge opens its SMS.
class SmsBalanceTab extends ConsumerWidget {
  const SmsBalanceTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (ref.watch(smsBalanceNeedsBranchProvider)) {
      return EmptyState(
        icon: LucideIcons.building2,
        message: l10n.smsBalancePickBranch,
        framed: false,
      );
    }
    return PagedListView<SmsBalanceMovement>(
      value: ref.watch(smsBalanceMovementsProvider),
      padding: const EdgeInsets.all(AppSpacing.s2),
      separatorHeight: AppSpacing.s1h,
      framedEmpty: false,
      emptyMessage: l10n.smsBalanceEmpty,
      placeholder: _skeletonMovement,
      onRefresh: () {
        ref.invalidate(smsSummaryProvider);
        return ref.refresh(smsBalanceMovementsProvider.future);
      },
      onLoadMore: () =>
          ref.read(smsBalanceMovementsProvider.notifier).loadMore(),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s2,
        children: [
          AsyncBlock<SmsSummary>(
            value: ref.watch(smsSummaryProvider),
            onRetry: () => ref.invalidate(smsSummaryProvider),
            loading: const SkeletonBox(height: 84),
            data: (summary) => switch (summary.balance) {
              final balance? => SmsBalanceCard(balance: balance),
              null => const SizedBox.shrink(),
            },
          ),
          FilterOptionChip<SmsLedgerType>(
            title: l10n.smsLedgerFilter,
            value: ref.watch(smsLedgerTypeProvider),
            options: [
              for (final type in SmsLedgerType.values)
                FilterOption(value: type, label: type.label(l10n)),
            ],
            onChanged: ref.read(smsLedgerTypeProvider.notifier).set,
          ),
        ],
      ),
      itemBuilder: (context, movement) {
        final logId = movement.smsLogId;
        return SmsMovementRow(
          movement: movement,
          onTap: logId == null
              ? null
              : () => SmsLogSheet.showById(context, logId),
        );
      },
    );
  }
}
