import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/enums/role_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_member_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One employee of the staff's list: avatar, name and the role under it; a tap opens the card.
class EmployeeListRow extends StatelessWidget {
  const EmployeeListRow({
    super.key,
    required this.employee,
    this.skeleton = false,
  });

  final Employee employee;

  /// The made-up row of the first-load skeleton: opens nothing.
  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final opens = !skeleton && employee.id > 0;
    final status = employee.activeStatus;
    return GroupMemberRow(
      id: employee.id,
      name: employee.fullName,
      imageUrl: employee.imageUrl,
      caption: employee.role?.label(l10n),
      badge: status == GroupStatus.inactive
          ? StatusBadge(label: status!.label(l10n), tone: status.tone)
          : null,
      showChevron: opens,
      onTap: opens
          ? () => context.push(AppRoutes.employeeCard(employee.id))
          : null,
    );
  }
}
