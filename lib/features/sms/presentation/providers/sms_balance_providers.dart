import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/sms/data/sms_repository.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_balance_movement.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_enums.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/providers/sms_providers.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/filter_value.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The movements are of one branch: a SuperAdmin on "all branches" picks one first.
final smsBalanceNeedsBranchProvider = Provider<bool>(
  (ref) =>
      ref.watch(currentRoleProvider) == Role.superAdmin &&
      ref.watch(centerIdFilterProvider) == null,
);

/// The movements' operation chip; `null` = all.
final smsLedgerTypeProvider =
    NotifierProvider.autoDispose<FilterValue<SmsLedgerType>, SmsLedgerType?>(
      FilterValue.new,
    );

/// What was added to the branch's SMS balance and taken from it in the period, newest first.
class SmsBalanceMovementsNotifier extends PagedNotifier<SmsBalanceMovement> {
  @override
  Future<PagedState<SmsBalanceMovement>> build() {
    ref
      ..watch(smsPeriodProvider)
      ..watch(smsLedgerTypeProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<SmsBalanceMovement>> fetchPage(
    int pageNumber,
    int pageSize,
  ) => ref
      .read(smsRepositoryProvider)
      .balanceMovements(
        pageNumber: pageNumber,
        pageSize: pageSize,
        range: ref.read(smsPeriodProvider)?.range(),
        type: ref.read(smsLedgerTypeProvider),
        centerId: ref.read(centerIdFilterProvider),
      );

  /// A campaign on its way charges the balance while the list is read: a new row pushes the last
  /// ones to the next page.
  @override
  Object? idOf(SmsBalanceMovement item) => item.id;
}

final smsBalanceMovementsProvider =
    AsyncNotifierProvider.autoDispose<
      SmsBalanceMovementsNotifier,
      PagedState<SmsBalanceMovement>
    >(SmsBalanceMovementsNotifier.new);
