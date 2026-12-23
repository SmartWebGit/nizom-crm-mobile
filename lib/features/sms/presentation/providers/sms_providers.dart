import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/sms/data/sms_repository.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_settings.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_counters.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log_filter.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_balance_providers.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/student_sms_providers.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/filter_value.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The period of the SMS screen (log, campaigns and the numbers on top); `null` — all time.
class SmsPeriod extends Notifier<FinancePeriod?> {
  @override
  FinancePeriod? build() => FinancePeriod.thisMonth;

  void set(FinancePeriod? period) => state = period;
}

final smsPeriodProvider =
    NotifierProvider.autoDispose<SmsPeriod, FinancePeriod?>(SmsPeriod.new);

SmsRange? _range(Ref ref) => ref.read(smsPeriodProvider)?.range();

/// The filters above the log.
class SmsLogFilterNotifier extends Notifier<SmsLogFilter> {
  @override
  SmsLogFilter build() => const SmsLogFilter();

  void set(SmsLogFilter filter) => state = filter;
}

final smsLogFilterProvider =
    NotifierProvider.autoDispose<SmsLogFilterNotifier, SmsLogFilter>(
      SmsLogFilterNotifier.new,
    );

/// Every SMS of the period, newest first.
class SmsLogsNotifier extends PagedNotifier<SmsLog> {
  @override
  Future<PagedState<SmsLog>> build() {
    ref
      ..watch(smsPeriodProvider)
      ..watch(smsLogFilterProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<SmsLog>> fetchPage(int pageNumber, int pageSize) =>
      ref
          .read(smsRepositoryProvider)
          .logs(
            pageNumber: pageNumber,
            pageSize: pageSize,
            range: _range(ref),
            filter: ref.read(smsLogFilterProvider),
            centerId: ref.read(centerIdFilterProvider),
          );
}

final smsLogsProvider =
    AsyncNotifierProvider.autoDispose<SmsLogsNotifier, PagedState<SmsLog>>(
      SmsLogsNotifier.new,
    );

/// One SMS in full: who sent it, what it is about, what happened to it, what the balance paid.
final smsLogDetailsProvider = FutureProvider.autoDispose.family<SmsLog, int>(
  (ref, id) => ref.watch(smsRepositoryProvider).log(id),
);

/// The campaigns' status chip (waiting, going, done, cancelled, scheduled); `null` = all.
final smsCampaignStatusProvider =
    NotifierProvider.autoDispose<
      FilterValue<SmsCampaignStatus>,
      SmsCampaignStatus?
    >(FilterValue.new);

/// The campaigns' source chip: [SmsSource.manual] or [SmsSource.bulk]; `null` = all.
final smsCampaignSourceProvider =
    NotifierProvider.autoDispose<FilterValue<SmsSource>, SmsSource?>(
      FilterValue.new,
    );

/// The campaigns of the period, newest first.
class SmsCampaignsNotifier extends PagedNotifier<SmsCampaign> {
  @override
  Future<PagedState<SmsCampaign>> build() {
    ref
      ..watch(smsPeriodProvider)
      ..watch(smsCampaignStatusProvider)
      ..watch(smsCampaignSourceProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<SmsCampaign>> fetchPage(
    int pageNumber,
    int pageSize,
  ) => ref
      .read(smsRepositoryProvider)
      .campaigns(
        pageNumber: pageNumber,
        pageSize: pageSize,
        range: _range(ref),
        status: ref.read(smsCampaignStatusProvider),
        source: ref.read(smsCampaignSourceProvider),
        centerId: ref.read(centerIdFilterProvider),
      );
}

final smsCampaignsProvider =
    AsyncNotifierProvider.autoDispose<
      SmsCampaignsNotifier,
      PagedState<SmsCampaign>
    >(SmsCampaignsNotifier.new);

/// The numbers of the period and the branch's SMS balance.
final smsSummaryProvider = FutureProvider.autoDispose<SmsSummary>((ref) {
  final range = ref.watch(smsPeriodProvider)?.range();
  return ref
      .watch(smsRepositoryProvider)
      .summary(range: range, centerId: ref.watch(centerIdFilterProvider));
});

/// The branch's limits of campaigns.
final smsCampaignSettingsProvider =
    FutureProvider.autoDispose<SmsCampaignSettings>(
      (ref) => ref
          .watch(smsRepositoryProvider)
          .settings(centerId: ref.watch(centerIdFilterProvider)),
    );

final smsActionsProvider = Provider<SmsActions>(SmsActions.new);

/// What the staff do in the SMS screen; the lists reload after each change.
class SmsActions {
  SmsActions(this._ref);

  final Ref _ref;

  SmsRepository get _repository => _ref.read(smsRepositoryProvider);

  void _reload() {
    _ref
      ..invalidate(smsLogsProvider)
      ..invalidate(smsLogDetailsProvider)
      ..invalidate(smsCampaignsProvider)
      ..invalidate(smsSummaryProvider)
      ..invalidate(smsBalanceMovementsProvider)
      ..invalidate(studentRecentSmsProvider)
      ..invalidate(studentSmsProvider);
  }

  Future<void> resend(int id) async {
    await _repository.resend(id);
    _reload();
  }

  Future<void> cancelCampaign(int id) async {
    await _repository.cancelCampaign(id);
    _reload();
  }

  Future<void> saveSettings(SmsCampaignSettings settings) async {
    await _repository.saveSettings(settings);
    _ref.invalidate(smsCampaignSettingsProvider);
  }

  /// Called after a campaign went out from its own screen.
  void campaignCreated() => _reload();
}
