import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_overview_item.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_group_marks.dart';

/// A subject of the student's cluster group: its name and how the student does in it. The row
/// around it opens the cluster's group as a whole.
class StudentSubjectRow extends StatelessWidget {
  const StudentSubjectRow({super.key, required this.subject});

  final StudentGroupOverviewItem subject;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          subject.subjectName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        StudentGroupMarks(group: subject),
      ],
    ),
  );
}
