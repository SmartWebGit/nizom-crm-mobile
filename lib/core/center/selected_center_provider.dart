import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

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

/// The branch a new record goes to (an application, say): a SuperAdmin's picked one, everyone
/// else's own from the sign-in. `null` when there is none (a SuperAdmin on "all branches"). Same
/// rule as the web's `useSelectedCenter().effectiveCenterId`.
final effectiveCenterIdProvider = Provider<int?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  if (user.role == Role.superAdmin) return ref.watch(selectedCenterIdProvider);
  final id = looseInt(user.centerId);
  return id != null && id > 0 ? id : null;
});
