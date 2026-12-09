import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/student/data/student_repository.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The signed-in student's wallet history page by page, newest first.
class WalletHistoryNotifier extends PagedNotifier<WalletLog> {
  @override
  Future<PagedState<WalletLog>> build() {
    ref.watch(selfStudentIdProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<WalletLog>> fetchPage(
    int pageNumber,
    int pageSize,
  ) async {
    final id = ref.read(selfStudentIdProvider);
    if (id == null) {
      return const PaginatedResponse(
        pageNumber: 1,
        pageSize: 0,
        totalPages: 1,
        totalRecords: 0,
        data: [],
      );
    }
    return ref
        .read(studentRepositoryProvider)
        .walletLogs(id, pageNumber: pageNumber, pageSize: pageSize);
  }
}

final walletHistoryProvider =
    AsyncNotifierProvider.autoDispose<
      WalletHistoryNotifier,
      PagedState<WalletLog>
    >(WalletHistoryNotifier.new);
