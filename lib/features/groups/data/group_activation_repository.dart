import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/activation_preview.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';

final groupActivationRepositoryProvider = Provider<GroupActivationRepository>(
  (ref) => GroupActivationRepository(ref.watch(dioProvider)),
);

/// A group's life after it is made: start, extend, finish, bring back, and the day payments count
/// from (`/api/GroupActivation/...`, `nizom-docs/api/group-activation.md`). Admin and Manager act
/// in their own branch; a SuperAdmin's request finds the group in any branch.
class GroupActivationRepository {
  GroupActivationRepository(this._dio);

  final Dio _dio;

  /// `code` of "activated, but the month's payment was not taken: the night job takes it".
  static const chargeFailedCode = 'ACTIVATION_CHARGE_FAILED';

  /// `code` of "say how the first period is paid" (the preview went stale meanwhile).
  static const firstPeriodRequiredCode = 'ACTIVATION_FIRST_PERIOD_REQUIRED';

  /// `GET /activation-preview/{id}`: what to ask before [activate]. Changes nothing.
  Future<ActivationPreview> activationPreview(int groupId) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/GroupActivation/activation-preview/$groupId',
      );
      return response.dataObject(ActivationPreview.fromJson);
    });
  }

  /// `POST /activate/{id}`: starts the group, builds its journal and takes this month's payment
  /// from the students' wallets. Returns `false` when the group started but the payment failed
  /// (`ACTIVATION_CHARGE_FAILED`): the night job takes it.
  Future<bool> activate(int groupId, {FirstPeriod? firstPeriod}) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/GroupActivation/activate/$groupId',
        queryParameters: {'firstPeriod': ?firstPeriod?.apiValue},
      );
      return response.data?['code'] != chargeFailedCode;
    });
  }

  /// `POST /extend/{id}?months=N`: the group runs [months] longer.
  Future<void> extend(int groupId, int months) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/GroupActivation/extend/$groupId',
        queryParameters: {'months': months},
      );
    });
  }

  /// `POST /complete/{id}`: finishes the group early. Unpaid months without a lesson held are
  /// dropped; the others stay debts.
  Future<void> complete(int groupId) {
    return guardApi(() async {
      await _dio.post<JsonObject>('/GroupActivation/complete/$groupId');
    });
  }

  /// `POST /reactivate/{id}`: brings a finished group back to its planned end. When that end has
  /// passed the server asks for [months] (400) and the group stays finished.
  Future<void> reactivate(int groupId, {int? months}) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/GroupActivation/reactivate/$groupId',
        queryParameters: {'months': ?months},
      );
    });
  }

  /// `PUT /billing-start/{id}`: payment periods count from [date] (Dushanbe day), and with
  /// [months] the group's term is set from it. SuperAdmin and Manager only.
  Future<void> setBillingStart(int groupId, DateTime date, {int? months}) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/GroupActivation/billing-start/$groupId',
        data: {'billingStartDate': formatApiDate(date), 'months': ?months},
      );
    });
  }
}
