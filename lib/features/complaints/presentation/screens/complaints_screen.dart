import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/complaints/domain/complaint_filter.dart';
import 'package:nizom_crm_mobile/features/complaints/domain/receipt_complaint.dart';
import 'package:nizom_crm_mobile/features/complaints/presentation/providers/complaints_providers.dart';
import 'package:nizom_crm_mobile/features/complaints/presentation/widgets/complaint_row.dart';
import 'package:nizom_crm_mobile/features/complaints/presentation/widgets/complaint_sheet.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_list_screen.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
const _skeletonComplaint = ReceiptComplaint(
  id: 0,
  text: 'I paid 1000 somoni, the receipt says 750',
  resolved: false,
  personName: 'Student Full Name',
  operationType: 'TopUp',
  amount: 750,
);

/// "Client complaints" (from "More" → "Money", Manager and SuperAdmin): what clients wrote from
/// the online receipt, open ones first. Read only: the answer to a client is given on the web.
class ComplaintsScreen extends ConsumerWidget {
  const ComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final page = ref.watch(complaintsProvider);
    final total = page.shownTotal;

    return AppListScreen(
      title: l10n.complaintsTitle,
      subtitle: total == null ? null : l10n.complaintsCount(total),
      actions: [ExcelShareButton(load: ref.read(exportComplaintsProvider))],
      filters: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
        child: AppSegmented<ComplaintFilter>(
          segments: [
            AppSegment(
              value: ComplaintFilter.open,
              label: l10n.complaintsStatusNew,
            ),
            AppSegment(
              value: ComplaintFilter.resolved,
              label: l10n.complaintsStatusResolved,
            ),
            AppSegment(value: ComplaintFilter.all, label: l10n.filterAll),
          ],
          selected: ref.watch(complaintFilterProvider),
          onChanged: ref.read(complaintFilterProvider.notifier).set,
        ),
      ),
      list: PagedListView<ReceiptComplaint>(
        value: page,
        padding: AppListScreen.listPadding,
        separatorHeight: AppSpacing.s1h,
        emptyMessage: l10n.complaintsEmpty,
        placeholder: _skeletonComplaint,
        onRefresh: () => ref.refresh(complaintsProvider.future),
        onLoadMore: () => ref.read(complaintsProvider.notifier).loadMore(),
        itemKey: (item) => item.id,
        itemBuilder: (context, item) => ComplaintRow(
          complaint: item,
          skeleton: identical(item, _skeletonComplaint),
          onTap: () => ComplaintSheet.show(context, item),
        ),
      ),
    );
  }
}
