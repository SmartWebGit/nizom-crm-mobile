import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_left_table.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_rating_table.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_students_table.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';

enum _MembersTab { students, rating, left }

/// The folder tabs of the group screen (DESIGN.md, "Группа"): "Students · 14 / Rating / Left · 2",
/// each with its table in the card under the tabs.
class GroupMembersTabs extends ConsumerStatefulWidget {
  const GroupMembersTabs({super.key, required this.groupId});

  final int groupId;

  @override
  ConsumerState<GroupMembersTabs> createState() => _GroupMembersTabsState();
}

class _GroupMembersTabsState extends ConsumerState<GroupMembersTabs> {
  _MembersTab _tab = _MembersTab.students;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final students = ref
        .watch(groupStudentsProvider(widget.groupId))
        .valueOrNull;
    final left = ref
        .watch(groupLeftStudentsProvider(widget.groupId))
        .valueOrNull;

    // A plain number in the label: a red counter would read as "something is waiting".
    String counted(String label, int count) =>
        count == 0 ? label : '$label · $count';

    return FolderTabs<_MembersTab>(
      selected: _tab,
      onChanged: (tab) => setState(() => _tab = tab),
      tabs: [
        FolderTab(
          value: _MembersTab.students,
          label: counted(l10n.groupTabStudents, students?.length ?? 0),
        ),
        FolderTab(value: _MembersTab.rating, label: l10n.groupTabRating),
        FolderTab(
          value: _MembersTab.left,
          label: counted(l10n.groupTabLeft, left?.length ?? 0),
        ),
      ],
      child: switch (_tab) {
        _MembersTab.students => GroupStudentsTable(groupId: widget.groupId),
        _MembersTab.rating => GroupRatingTable(groupId: widget.groupId),
        _MembersTab.left => GroupLeftTable(groupId: widget.groupId),
      },
    );
  }
}
