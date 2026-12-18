import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/my_groups_provider.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/my_students_provider.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/my_student_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
final _skeletonStudent = StudentListItem.fromJson({
  'fullName': 'Student Full Name',
  'groups': [
    {'name': 'English Intermediate B1', 'type': 'Group'},
  ],
});

/// "My students" (opened from the header of "My groups"): everyone who studies in the mentor's
/// groups now, with a search by name. Not on the canvas: the owner's decision of 2026-12-09.
class MyStudentsScreen extends ConsumerWidget {
  const MyStudentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.myStudentsTitle),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
            child: SearchField(
              hint: l10n.groupsSearchHint,
              onChanged: ref.read(myStudentsSearchProvider.notifier).set,
            ),
          ),
          Expanded(
            child: PagedListView<StudentListItem>(
              value: ref.watch(myStudentsProvider),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.s3,
                AppSpacing.screenH,
                AppSpacing.s5,
              ),
              separatorHeight: AppSpacing.s1h,
              emptyMessage: l10n.myStudentsEmpty,
              placeholder: _skeletonStudent,
              onRefresh: () {
                ref.invalidate(myGroupsProvider);
                return ref.refresh(myStudentsProvider.future);
              },
              onLoadMore: () =>
                  ref.read(myStudentsProvider.notifier).loadMore(),
              itemKey: (item) => item.id,
              itemBuilder: (context, student) => MyStudentRow(
                student: student,
                skeleton: identical(student, _skeletonStudent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
