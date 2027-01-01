import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidate_link_provider.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidates_providers.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/candidate_create_sheet.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/candidate_link_button.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/candidate_row.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/candidate_sheet.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/candidates_filters_bar.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_list_screen.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
const _skeletonCandidate = Candidate(
  id: 0,
  fullName: 'Applicant Full Name',
  courseName: 'English Intermediate',
  age: 14,
  status: CandidateStatus.fresh,
);

/// "Applications": who wants to study, from the site or added at the desk, new ones first; a row
/// rings the person or opens the application to move its status. "+" adds one for a call or a
/// visit (`candidates:create`).
class CandidatesScreen extends ConsumerWidget {
  const CandidatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final role = ref.watch(currentRoleProvider);
    final mayCreate = can(role, AppAction.candidatesCreate);
    final formLink = ref.watch(candidateFormLinkProvider);
    final page = ref.watch(candidatesProvider);
    final total = page.shownTotal;

    return AppListScreen(
      title: l10n.candidatesTitle,
      subtitle: total == null ? null : l10n.candidatesCount(total),
      actions: [
        if (can(role, AppAction.candidatesExport))
          ExcelShareButton(load: ref.read(exportCandidatesProvider)),
      ],
      onAdd: mayCreate ? () => CandidateCreateSheet.show(context) : null,
      addTooltip: l10n.candidateCreate,
      filters: const CandidatesFiltersBar(),
      list: PagedListView<Candidate>(
        value: page,
        padding: AppListScreen.listPadding,
        separatorHeight: AppSpacing.s1h,
        emptyMessage: l10n.candidatesEmpty,
        header: formLink == null ? null : CandidateLinkButton(link: formLink),
        placeholder: _skeletonCandidate,
        onRefresh: () => ref.refresh(candidatesProvider.future),
        onLoadMore: () => ref.read(candidatesProvider.notifier).loadMore(),
        itemKey: (item) => item.id,
        itemBuilder: (context, candidate) => CandidateRow(
          candidate: candidate,
          onTap: () => CandidateSheet.show(context, candidate),
        ),
      ),
    );
  }
}
