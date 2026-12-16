import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_log_filters.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_log_row.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/widgets/sms_log_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

const _skeletonLog = SmsLog(
  id: 0,
  status: SmsLogStatus.sent,
  text: 'Hello! Your lesson starts tomorrow at 16:00.',
  phoneNumber: '992900000000',
  recipientName: 'Student Full Name',
  event: SmsEventType.custom,
);

/// The log tab: search, the filters and every SMS of the period; a row opens the SMS.
class SmsLogTab extends ConsumerWidget {
  const SmsLogTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(smsLogFilterProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s2),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
          child: SearchField(
            hint: l10n.smsSearchHint,
            initialValue: filter.search,
            onChanged: (search) => ref
                .read(smsLogFilterProvider.notifier)
                .set(ref.read(smsLogFilterProvider).copyWith(search: search)),
          ),
        ),
        const SizedBox(height: AppSpacing.s2),
        const SmsLogFilters(),
        Expanded(
          child: PagedListView<SmsLog>(
            value: ref.watch(smsLogsProvider),
            padding: const EdgeInsets.all(AppSpacing.s2),
            separatorHeight: AppSpacing.s1h,
            framedEmpty: false,
            emptyMessage: l10n.smsLogEmpty,
            placeholder: _skeletonLog,
            onRefresh: () => ref.refresh(smsLogsProvider.future),
            onLoadMore: () => ref.read(smsLogsProvider.notifier).loadMore(),
            itemBuilder: (context, log) => SmsLogRow(
              log: log,
              onTap: () => SmsLogSheet.show(context, log),
            ),
          ),
        ),
      ],
    );
  }
}
