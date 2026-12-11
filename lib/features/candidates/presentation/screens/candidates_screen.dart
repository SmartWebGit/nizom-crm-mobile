import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/providers/candidates_providers.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/candidate_create_sheet.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/candidate_row.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/candidate_sheet.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/widgets/candidates_filters_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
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
    final mayCreate = can(
      ref.watch(currentRoleProvider),
      AppAction.candidatesCreate,
    );

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.candidatesTitle),
        actions: [
          if (mayCreate)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: AppIconButton(
                icon: LucideIcons.plus,
                tooltip: l10n.candidateCreate,
                onPressed: () => CandidateCreateSheet.show(context),
              ),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.s2),
          const CandidatesFiltersBar(),
          Expanded(
            child: PagedListView<Candidate>(
              value: ref.watch(candidatesProvider),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.s3,
                AppSpacing.screenH,
                AppSpacing.s5,
              ),
              separatorHeight: AppSpacing.s1h,
              emptyMessage: l10n.candidatesEmpty,
              placeholder: _skeletonCandidate,
              onRefresh: () => ref.refresh(candidatesProvider.future),
              onLoadMore: () =>
                  ref.read(candidatesProvider.notifier).loadMore(),
              itemBuilder: (context, candidate) => CandidateRow(
                candidate: candidate,
                onTap: () => CandidateSheet.show(context, candidate),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
