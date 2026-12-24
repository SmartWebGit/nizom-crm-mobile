import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentors_providers.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_form_sheet.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_list_row.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentors_filters_bar.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_list_screen.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
final _skeletonMentor = MentorProfile.fromJson(const {
  'fullName': 'Mentor Full Name',
  'groupsCount': 3,
  'studentsCount': 40,
});

/// "Mentors" of the branch (from "More"): a search by name or phone, a row per teacher with a red
/// mark when they have no payroll contract; a row opens the card, "+" adds a teacher.
class MentorsScreen extends ConsumerWidget {
  const MentorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final page = ref.watch(mentorsProvider);
    final total = page.shownTotal;

    return AppListScreen(
      title: l10n.mentorsTitle,
      subtitle: total == null ? null : l10n.mentorsCount(total),
      actions: [
        if (can(ref.watch(currentRoleProvider), AppAction.mentorsExport))
          ExcelShareButton(load: ref.read(exportMentorsProvider)),
      ],
      onAdd: can(ref.watch(currentRoleProvider), AppAction.mentorsCreate)
          ? () => MentorFormSheet.create(context)
          : null,
      addTooltip: l10n.mentorCreateTitle,
      filters: const MentorsFiltersBar(),
      list: PagedListView<MentorProfile>(
        value: page,
        padding: AppListScreen.listPadding,
        separatorHeight: AppSpacing.s1h,
        emptyMessage: l10n.mentorsEmpty,
        placeholder: _skeletonMentor,
        onRefresh: () => ref.refresh(mentorsProvider.future),
        onLoadMore: () => ref.read(mentorsProvider.notifier).loadMore(),
        itemKey: (item) => item.id,
        itemBuilder: (context, mentor) => MentorListRow(
          mentor: mentor,
          skeleton: identical(mentor, _skeletonMentor),
        ),
      ),
    );
  }
}
