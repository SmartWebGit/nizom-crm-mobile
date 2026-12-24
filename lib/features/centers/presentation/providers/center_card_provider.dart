import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/centers/data/centers_repository.dart';
import 'package:nizom_crm_mobile/features/centers/domain/center_card.dart';

/// The branch the staff work in; `null` for a SuperAdmin on "all branches".
final centerCardProvider = FutureProvider.autoDispose<CenterCard?>((ref) async {
  final id = ref.watch(effectiveCenterIdProvider);
  return id == null ? null : ref.watch(centersRepositoryProvider).card(id);
});

final centerActionsProvider = Provider<CenterActions>(CenterActions.new);

/// What the staff change in their own branch; its card reloads after.
class CenterActions {
  CenterActions(this._ref);

  final Ref _ref;

  Future<void> setLanguage(int centerId, String language) async {
    await _ref.read(centersRepositoryProvider).setLanguage(centerId, language);
    _ref.invalidate(centerCardProvider);
  }
}
