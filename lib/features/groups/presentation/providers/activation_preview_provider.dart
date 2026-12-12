import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/groups/data/group_activation_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/activation_preview.dart';

/// What to ask before a group starts. Read afresh each time the sheet opens: "today" and the
/// billing start may have moved since.
final activationPreviewProvider = FutureProvider.autoDispose
    .family<ActivationPreview, int>(
      (ref, groupId) => ref
          .watch(groupActivationRepositoryProvider)
          .activationPreview(groupId),
    );
