import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';

/// The center a SuperAdmin has picked (null = none yet). The picker UI comes later; the rest of
/// the app already reads the result through [centerIdFilterProvider].
class SelectedCenterController extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int? centerId) => state = centerId;
}

final selectedCenterIdProvider =
    NotifierProvider<SelectedCenterController, int?>(
      SelectedCenterController.new,
    );

/// The `CenterId` query parameter for list endpoints: the picked center for a SuperAdmin, `null`
/// for every other role (the backend takes their center from the JWT). Same rule as the web's
/// `useSelectedCenter().centerId`. The one place this is decided.
final centerIdFilterProvider = Provider<int?>((ref) {
  final role = ref.watch(currentRoleProvider);
  if (role != Role.superAdmin) return null;
  return ref.watch(selectedCenterIdProvider);
});
