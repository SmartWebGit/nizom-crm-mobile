import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/utils/provider_retry.dart';
import 'package:nizom_crm_mobile/features/groups/data/join_preview_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/join_preview.dart';

/// Read afresh each time a dialog opens: "today" decides the period and the lessons left.
final joinPreviewProvider = FutureProvider.autoDispose
    .family<JoinPreview, JoinTarget>(
      (ref, target) => ref.watch(joinPreviewRepositoryProvider).get(target),
      retry: noProviderRetry,
    );
