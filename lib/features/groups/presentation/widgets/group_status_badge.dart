import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Badge for a group status; nothing for a status the app does not know. [member]: said to a
/// student of the group ("Not started yet" instead of "Inactive").
class GroupStatusBadge extends StatelessWidget {
  const GroupStatusBadge({
    super.key,
    required this.status,
    this.member = false,
  });

  final GroupStatus? status;
  final bool member;

  @override
  Widget build(BuildContext context) {
    final value = status;
    if (value == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    return member
        ? StatusBadge(label: value.memberLabel(l10n), tone: value.memberTone)
        : StatusBadge(label: value.groupLabel(l10n), tone: value.tone);
  }
}
