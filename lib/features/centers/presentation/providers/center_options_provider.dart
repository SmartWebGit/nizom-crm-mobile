import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/features/centers/data/centers_repository.dart';
import 'package:nizom_crm_mobile/features/centers/domain/center_option.dart';

/// List of centers for the SuperAdmin center switcher. Scoped to the signed-in user and
/// auto-disposed so account switches and cold-start errors never stick.
final centerOptionsProvider = FutureProvider.autoDispose<List<CenterOption>>((
  ref,
) {
  ref.watch(currentUserProvider.select((user) => user?.id));
  return ref.watch(centersRepositoryProvider).simple();
});
