import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/complaints/data/complaints_repository.dart';
import 'package:nizom_crm_mobile/features/complaints/domain/complaint_filter.dart';
import 'package:nizom_crm_mobile/features/complaints/domain/receipt_complaint.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// Which complaints the list shows; the open ones first, as the manager comes to read those.
class ComplaintFilterController extends Notifier<ComplaintFilter> {
  @override
  ComplaintFilter build() => ComplaintFilter.open;

  void set(ComplaintFilter filter) => state = filter;
}

final complaintFilterProvider =
    NotifierProvider.autoDispose<ComplaintFilterController, ComplaintFilter>(
      ComplaintFilterController.new,
    );

/// The complaints page by page; reloads from page 1 when the view or a SuperAdmin's branch
/// changes.
class ComplaintsNotifier extends PagedNotifier<ReceiptComplaint> {
  @override
  Future<PagedState<ReceiptComplaint>> build() {
    ref
      ..watch(complaintFilterProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<ReceiptComplaint>> fetchPage(
    int pageNumber,
    int pageSize,
  ) {
    return ref
        .read(complaintsRepositoryProvider)
        .getPage(
          pageNumber: pageNumber,
          pageSize: pageSize,
          filter: ref.read(complaintFilterProvider),
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final complaintsProvider =
    AsyncNotifierProvider.autoDispose<
      ComplaintsNotifier,
      PagedState<ReceiptComplaint>
    >(ComplaintsNotifier.new);

/// The Excel file of the complaints on screen: the same status, every page.
final exportComplaintsProvider = Provider<Future<ExcelFile> Function()>(
  (ref) =>
      () => ref
          .read(complaintsRepositoryProvider)
          .export(
            filter: ref.read(complaintFilterProvider),
            centerId: ref.read(centerIdFilterProvider),
          ),
);
