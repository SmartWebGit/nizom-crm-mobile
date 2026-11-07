import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/profile/data/user_repository.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';

/// Full profile of the signed-in user. Auto-disposed, so leaving the tab and coming back reloads it.
final userProfileProvider = FutureProvider.autoDispose<UserProfile>(
  (ref) => ref.watch(userRepositoryProvider).me(),
);
