import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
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
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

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
    final theme = Theme.of(context);
    final page = ref.watch(mentorsProvider);
    final total = page.isLoading ? null : page.value?.totalRecords;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.mentorsTitle),
            if (total != null)
              Text(
                l10n.mentorsCount(total),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          if (can(ref.watch(currentRoleProvider), AppAction.mentorsCreate))
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: AppIconButton(
                icon: LucideIcons.plus,
                tooltip: l10n.mentorCreateTitle,
                onPressed: () => MentorFormSheet.create(context),
              ),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.s2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
            child: SearchField(
              hint: l10n.mentorsSearchHint,
              onChanged: ref.read(mentorsSearchProvider.notifier).set,
            ),
          ),
          Expanded(
            child: PagedListView<MentorProfile>(
              value: page,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.s3,
                AppSpacing.screenH,
                AppSpacing.s5,
              ),
              separatorHeight: AppSpacing.s1h,
              emptyMessage: l10n.mentorsEmpty,
              placeholder: _skeletonMentor,
              onRefresh: () => ref.refresh(mentorsProvider.future),
              onLoadMore: () => ref.read(mentorsProvider.notifier).loadMore(),
              itemBuilder: (context, mentor) => MentorListRow(
                mentor: mentor,
                skeleton: identical(mentor, _skeletonMentor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
