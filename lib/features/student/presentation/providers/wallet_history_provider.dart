import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/student/data/student_repository.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// One student's wallet history page by page, newest first: the student's own (`/profile/wallet`)
/// or any student's for the branch's staff (`/students/:id/wallet`).
class WalletHistoryNotifier extends PagedNotifier<WalletLog> {
  WalletHistoryNotifier(this.studentId);

  final int studentId;

  @override
  Future<PagedState<WalletLog>> build() => loadFirstPage();

  @override
  Future<PaginatedResponse<WalletLog>> fetchPage(
    int pageNumber,
    int pageSize,
  ) => ref
      .read(studentRepositoryProvider)
      .walletLogs(studentId, pageNumber: pageNumber, pageSize: pageSize);
}

final walletHistoryProvider = AsyncNotifierProvider.autoDispose
    .family<WalletHistoryNotifier, PagedState<WalletLog>, int>(
      WalletHistoryNotifier.new,
    );

/// How many operations the wallet screen lists before "All operations".
const int walletRecentLogsShown = 5;

/// The newest operations of one student's wallet, for the wallet screen and the staff's card.
final walletRecentLogsProvider = FutureProvider.autoDispose
    .family<List<WalletLog>, int>((ref, studentId) async {
      final page = await ref
          .watch(studentRepositoryProvider)
          .walletLogs(
            studentId,
            pageNumber: 1,
            pageSize: walletRecentLogsShown,
          );
      return page.data;
    });

/// The picture of one operation's receipt, by its code.
final walletReceiptImageProvider = FutureProvider.autoDispose
    .family<Uint8List, String>(
      (ref, code) => ref.watch(studentRepositoryProvider).receiptImage(code),
    );
