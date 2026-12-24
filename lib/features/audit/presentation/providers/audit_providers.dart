import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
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

/// A narrowing picked from a row of a journal (one employee, one IP address): the [value] the server
/// filters by and the [label] the filter chip shows.
typedef AuditPick<T> = ({T value, String label});

class AuditPickNotifier<T> extends Notifier<AuditPick<T>?> {
  @override
  AuditPick<T>? build() => null;

  void set(T value, String label) => state = (value: value, label: label);

  void clear() => state = null;
}

const _recentLogins = 10;

/// The last sign-ins of one person ([userId]) for their card. Without dates the server gives only
/// the current month, and on the 1st it would look as if nobody ever came in; so a year back, the
/// longest period it takes.
final recentLoginsProvider = FutureProvider.autoDispose
    .family<List<LoginLog>, int>((ref, userId) async {
      final today = dushanbeNow();
      final page = await ref
          .watch(auditRepositoryProvider)
          .logins(
            pageNumber: 1,
            pageSize: _recentLogins,
            range: (
              from: DateTime(today.year, today.month, today.day - 364),
              to: today,
            ),
            userId: userId,
          );
      return page.data;
    });

/// The employee the change history is narrowed to (`userId`).
final auditActionUserProvider =
    NotifierProvider.autoDispose<AuditPickNotifier<int>, AuditPick<int>?>(
      AuditPickNotifier.new,
    );

/// The employee and the IP address the login log is narrowed to (`userId`, `ipAddress`).
final auditLoginUserProvider =
    NotifierProvider.autoDispose<AuditPickNotifier<int>, AuditPick<int>?>(
      AuditPickNotifier.new,
    );

final auditLoginIpProvider =
    NotifierProvider.autoDispose<AuditPickNotifier<String>, AuditPick<String>?>(
      AuditPickNotifier.new,
    );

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
      ..watch(auditActionUserProvider)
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
          userId: ref.read(auditActionUserProvider)?.value,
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
      ..watch(auditLoginUserProvider)
      ..watch(auditLoginIpProvider)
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
          userId: ref.read(auditLoginUserProvider)?.value,
          ipAddress: ref.read(auditLoginIpProvider)?.value,
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final loginLogsProvider =
    AsyncNotifierProvider.autoDispose<LoginLogsNotifier, PagedState<LoginLog>>(
      LoginLogsNotifier.new,
    );

/// The record whose history is asked: the table (`Student`, `Group`, `Mentor`, `User`...) and its
/// id, as the web's `AuditTarget`.
typedef AuditTarget = ({String entityType, int entityId});

/// The whole history of one record, newest first, page by page (no period, no branch filter: the
/// server shows a Manager only their own branch).
class AuditHistoryNotifier extends PagedNotifier<AuditRecord> {
  AuditHistoryNotifier(this.target);

  final AuditTarget target;

  @override
  Future<PagedState<AuditRecord>> build() => loadFirstPage();

  @override
  Future<PaginatedResponse<AuditRecord>> fetchPage(int page, int size) {
    return ref
        .read(auditRepositoryProvider)
        .history(
          entityType: target.entityType,
          entityId: target.entityId,
          pageNumber: page,
          pageSize: size,
        );
  }
}

final auditHistoryProvider = AsyncNotifierProvider.autoDispose
    .family<AuditHistoryNotifier, PagedState<AuditRecord>, AuditTarget>(
      AuditHistoryNotifier.new,
    );
