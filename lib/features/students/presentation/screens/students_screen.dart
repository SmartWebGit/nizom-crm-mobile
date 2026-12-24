import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/excel_share_button.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/my_students_provider.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_form_sheet.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_list_row.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/students_filters_bar.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_list_screen.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
final _skeletonStudent = StudentListItem.fromJson(const {
  'fullName': 'Student Full Name',
  'groups': [
    {'name': 'English Intermediate B1', 'type': 'Group'},
  ],
});

/// "Students", a tab of the staff's bottom bar: every student of the branch with a search and the
/// web's filters;
/// a row opens the student's card. `GET /api/Student/filter` keeps to the role, so the
/// list is the same one a mentor's "My students" reads, only the whole branch.
class StudentsScreen extends ConsumerWidget {
  const StudentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final page = ref.watch(myStudentsProvider);
    final total = page.shownTotal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            AppSpacing.s4,
            AppSpacing.screenH,
            AppSpacing.s3,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.navStudents, style: theme.textTheme.titleLarge),
                    if (total != null)
                      Text(
                        l10n.studentsCount(total),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (can(ref.watch(currentRoleProvider), AppAction.studentsExport))
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.s2),
                  child: ExcelShareButton(
                    load: ref.read(exportStudentsProvider),
                  ),
                ),
              if (can(ref.watch(currentRoleProvider), AppAction.studentsCreate))
                AppIconButton(
                  icon: LucideIcons.plus,
                  variant: AppIconButtonVariant.primary,
                  tooltip: l10n.studentCreateTitle,
                  onPressed: () => StudentFormSheet.create(context),
                ),
            ],
          ),
        ),
        const StudentsFiltersBar(),
        Expanded(
          child: PagedListView<StudentListItem>(
            value: page,
            padding: AppListScreen.listPadding,
            separatorHeight: AppSpacing.s1h,
            emptyMessage: l10n.myStudentsEmpty,
            placeholder: _skeletonStudent,
            onRefresh: () => ref.refresh(myStudentsProvider.future),
            onLoadMore: () => ref.read(myStudentsProvider.notifier).loadMore(),
            itemKey: (item) => item.id,
            itemBuilder: (context, student) => StudentListRow(
              student: student,
              skeleton: identical(student, _skeletonStudent),
            ),
          ),
        ),
      ],
    );
  }
}
