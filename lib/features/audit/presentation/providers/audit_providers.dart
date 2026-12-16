import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/audit/data/audit_repository.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_logs.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_record.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The filters of one journal: the period (a year at most, so no "all time") and one choice.
class AuditFilter<T> {
  const AuditFilter({this.period = FinancePeriod.thisMonth, this.value});

  final FinancePeriod period;
  final T? value;
}

class AuditFilterNotifier<T> extends Notifier<AuditFilter<T>> {
  @override
  AuditFilter<T> build() => AuditFilter<T>();

  void setPeriod(FinancePeriod period) =>
      state = AuditFilter(period: period, value: state.value);

  void setValue(T? value) =>
      state = AuditFilter(period: state.period, value: value);
}

/// The change history: by action or by what changed.
final auditActionFilterProvider =
    NotifierProvider.autoDispose<
      AuditFilterNotifier<AuditActionKind>,
      AuditFilter<AuditActionKind>
    >(AuditFilterNotifier.new);

final auditEntityFilterProvider =
    NotifierProvider.autoDispose<
      AuditFilterNotifier<String>,
      AuditFilter<String>
    >(AuditFilterNotifier.new);

final auditExportFilterProvider =
    NotifierProvider.autoDispose<
      AuditFilterNotifier<String>,
      AuditFilter<String>
    >(AuditFilterNotifier.new);

/// The login log: by result; `true` in [AuditFilter.value] of [auditFailedOnlyProvider] — failed only.
final auditLoginFilterProvider =
    NotifierProvider.autoDispose<
      AuditFilterNotifier<LoginResult>,
      AuditFilter<LoginResult>
    >(AuditFilterNotifier.new);

final auditFailedOnlyProvider =
    NotifierProvider.autoDispose<AuditFilterNotifier<bool>, AuditFilter<bool>>(
      AuditFilterNotifier.new,
    );

class AuditActionsNotifier extends PagedNotifier<AuditAction> {
  @override
  Future<PagedState<AuditAction>> build() {
    ref
      ..watch(auditActionFilterProvider)
      ..watch(auditEntityFilterProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<AuditAction>> fetchPage(int page, int size) {
    final filter = ref.read(auditActionFilterProvider);
    return ref
        .read(auditRepositoryProvider)
        .actions(
          pageNumber: page,
          pageSize: size,
          range: filter.period.range(),
          action: filter.value,
          entityType: ref.read(auditEntityFilterProvider).value,
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final auditActionsProvider =
    AsyncNotifierProvider.autoDispose<
      AuditActionsNotifier,
      PagedState<AuditAction>
    >(AuditActionsNotifier.new);

/// Every record of an action whose list was cut at 50.
final auditActionDetailProvider = FutureProvider.autoDispose
    .family<AuditAction, String>(
      (ref, id) => ref.watch(auditRepositoryProvider).action(id),
    );

class ExportLogsNotifier extends PagedNotifier<ExportLog> {
  @override
  Future<PagedState<ExportLog>> build() {
    ref
      ..watch(auditExportFilterProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<ExportLog>> fetchPage(int page, int size) {
    final filter = ref.read(auditExportFilterProvider);
    return ref
        .read(auditRepositoryProvider)
        .exportLogs(
          pageNumber: page,
          pageSize: size,
          range: filter.period.range(),
          exportType: filter.value,
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final exportLogsProvider =
    AsyncNotifierProvider.autoDispose<
      ExportLogsNotifier,
      PagedState<ExportLog>
    >(ExportLogsNotifier.new);

class LoginLogsNotifier extends PagedNotifier<LoginLog> {
  @override
  Future<PagedState<LoginLog>> build() {
    ref
      ..watch(auditLoginFilterProvider)
      ..watch(auditFailedOnlyProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<LoginLog>> fetchPage(int page, int size) {
    final filter = ref.read(auditLoginFilterProvider);
    return ref
        .read(auditRepositoryProvider)
        .logins(
          pageNumber: page,
          pageSize: size,
          range: filter.period.range(),
          result: filter.value,
          failedOnly: ref.read(auditFailedOnlyProvider).value ?? false,
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final loginLogsProvider =
    AsyncNotifierProvider.autoDispose<LoginLogsNotifier, PagedState<LoginLog>>(
      LoginLogsNotifier.new,
    );
