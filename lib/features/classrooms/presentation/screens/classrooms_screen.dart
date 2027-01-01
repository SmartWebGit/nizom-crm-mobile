import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/providers/classrooms_providers.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/widgets/classroom_form_sheet.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/widgets/classroom_list_row.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_list_screen.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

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
    final page = ref.watch(classroomsProvider);
    final total = page.shownTotal;
    final role = ref.watch(currentRoleProvider);
    final mayCreate = can(role, AppAction.classroomsCreate);
    final showBranch =
        role == Role.superAdmin && ref.watch(centerIdFilterProvider) == null;

    return AppListScreen(
      title: l10n.classroomsTitle,
      subtitle: total == null ? null : l10n.classroomsCount(total),
      onAdd: mayCreate ? () => ClassroomFormSheet.create(context) : null,
      addTooltip: l10n.classroomsCreateTitle,
      filters: AppFilterBar(
        searchHint: l10n.classroomsSearchHint,
        onSearch: ref.read(classroomsSearchProvider.notifier).set,
      ),
      list: PagedListView<Classroom>(
        value: page,
        padding: AppListScreen.listPadding,
        separatorHeight: AppSpacing.s1h,
        emptyMessage: l10n.classroomsEmpty,
        placeholder: _skeletonClassroom,
        onRefresh: () => ref.refresh(classroomsProvider.future),
        onLoadMore: () => ref.read(classroomsProvider.notifier).loadMore(),
        itemKey: (item) => item.id,
        itemBuilder: (context, classroom) => ClassroomListRow(
          classroom: classroom,
          showBranch: showBranch,
          skeleton: identical(classroom, _skeletonClassroom),
        ),
      ),
    );
  }
}
