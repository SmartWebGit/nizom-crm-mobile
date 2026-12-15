import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/providers/classrooms_providers.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/widgets/classroom_form_sheet.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/widgets/classroom_list_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
final _skeletonClassroom = Classroom.fromJson(const {
  'name': 'Classroom 204',
  'capacity': 14,
});

/// "Classrooms" of the branch (from "More" → "Study", the web's "Auditoriums"): a search by name
/// and a row per room; a row opens the card with the day's schedule, "+" adds a room.
class ClassroomsScreen extends ConsumerWidget {
  const ClassroomsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final page = ref.watch(classroomsProvider);
    final total = page.isLoading ? null : page.value?.totalRecords;
    final mayCreate = can(
      ref.watch(currentRoleProvider),
      AppAction.classroomsCreate,
    );

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.classroomsTitle),
            if (total != null)
              Text(
                l10n.classroomsCount(total),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          if (mayCreate)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: AppIconButton(
                icon: LucideIcons.plus,
                tooltip: l10n.classroomsCreateTitle,
                onPressed: () => ClassroomFormSheet.create(context),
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
              hint: l10n.classroomsSearchHint,
              onChanged: ref.read(classroomsSearchProvider.notifier).set,
            ),
          ),
          Expanded(
            child: PagedListView<Classroom>(
              value: page,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.s3,
                AppSpacing.screenH,
                AppSpacing.s5,
              ),
              separatorHeight: AppSpacing.s1h,
              emptyMessage: l10n.classroomsEmpty,
              placeholder: _skeletonClassroom,
              onRefresh: () => ref.refresh(classroomsProvider.future),
              onLoadMore: () =>
                  ref.read(classroomsProvider.notifier).loadMore(),
              itemBuilder: (context, classroom) => ClassroomListRow(
                classroom: classroom,
                skeleton: identical(classroom, _skeletonClassroom),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
