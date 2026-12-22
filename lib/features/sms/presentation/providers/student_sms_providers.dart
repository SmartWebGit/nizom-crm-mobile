import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/sms/data/sms_repository.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_log_filter.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// How many of a student's latest SMS the card shows before "All SMS".
const studentSmsRecentShown = 3;

/// The newest SMS about one student, of all time.
final studentRecentSmsProvider = FutureProvider.autoDispose
    .family<List<SmsLog>, int>((ref, studentId) async {
      final page = await ref
          .watch(smsRepositoryProvider)
          .logs(
            pageNumber: 1,
            pageSize: studentSmsRecentShown,
            filter: SmsLogFilter(studentId: studentId),
          );
      return page.data;
    });

/// Every SMS about one student page by page, newest first. No branch is sent: the student names
/// it, like on the web.
class StudentSmsNotifier extends PagedNotifier<SmsLog> {
  StudentSmsNotifier(this.studentId);

  final int studentId;

  @override
  Future<PagedState<SmsLog>> build() => loadFirstPage();

  @override
  Future<PaginatedResponse<SmsLog>> fetchPage(int pageNumber, int pageSize) =>
      ref
          .read(smsRepositoryProvider)
          .logs(
            pageNumber: pageNumber,
            pageSize: pageSize,
            filter: SmsLogFilter(studentId: studentId),
          );
}

final studentSmsProvider = AsyncNotifierProvider.autoDispose
    .family<StudentSmsNotifier, PagedState<SmsLog>, int>(
      StudentSmsNotifier.new,
    );
