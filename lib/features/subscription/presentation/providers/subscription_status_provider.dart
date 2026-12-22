import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/subscription/data/subscription_repository.dart';
import 'package:nizom_crm_mobile/features/subscription/domain/subscription_status.dart';

/// The branch's subscription for its Admin and Manager, `null` for everyone else. Each answer also
/// sets or lifts the app's read-only mode, so buttons lock before the server has to refuse (402).
final subscriptionStatusProvider = FutureProvider<SubscriptionStatus?>((
  ref,
) async {
  final user = ref.watch(currentUserProvider);
  if (user == null || (user.role != Role.admin && user.role != Role.manager)) {
    return null;
  }
  final status = await ref.watch(subscriptionRepositoryProvider).status();
  if (!ref.mounted) return status;
  ref.read(subscriptionProvider.notifier).setIsReadOnly(status.isReadOnly);
  return status;
});
