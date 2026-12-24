import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_overview_item.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_card_header.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_group_entry_list.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// A student's groups on a card of their own, under [title].
class StudentGroupsCard extends StatelessWidget {
  const StudentGroupsCard({
    super.key,
    required this.groups,
    required this.title,
  });

  /// Current and past together; the list splits them.
  final List<StudentGroupOverviewItem> groups;
  final String title;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileCardHeader(title: title),
          const SizedBox(height: AppSpacing.s3),
          StudentGroupEntryList(groups: groups),
        ],
      ),
    );
  }
}
