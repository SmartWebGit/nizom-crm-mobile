import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/features/parent/data/parent_repository.dart';
import 'package:nizom_crm_mobile/features/parent/domain/parent_child.dart';

/// All children linked to the signed-in parent's phone across all branches.
/// Scoped to the current signed-in user so switching accounts never shows stale children.
final parentChildrenProvider = FutureProvider.autoDispose<List<ParentChild>>((
  ref,
) {
  ref.watch(currentUserProvider.select((u) => u?.id));
  return ref.watch(parentRepositoryProvider).children();
});

/// Which child's events are shown on the parent home (`null` = all children).
final selectedParentChildIdProvider =
    NotifierProvider.autoDispose<SelectedParentChildIdNotifier, int?>(
      SelectedParentChildIdNotifier.new,
    );

class SelectedParentChildIdNotifier extends Notifier<int?> {
  @override
  int? build() {
    ref.watch(currentUserProvider.select((u) => u?.id));
    return null;
  }

  void select(int? childId) => state = childId;
}
