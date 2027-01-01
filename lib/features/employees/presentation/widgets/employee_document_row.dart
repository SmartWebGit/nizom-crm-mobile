import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/providers/employee_actions.dart';
import 'package:nizom_crm_mobile/features/people/presentation/upload_person_document.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_document_row.dart';

/// The employee's document (a copy of the passport, a diploma): "Open", or "Upload" while there is
/// none, for those who may change this employee.
class EmployeeDocumentRow extends ConsumerWidget {
  const EmployeeDocumentRow({super.key, required this.employee});

  final Employee employee;

  /// Picks the employee's new document from the phone and sends it.
  static Future<void> upload(
    BuildContext context,
    WidgetRef ref,
    Employee employee,
  ) {
    final actions = ref.read(employeeActionsProvider);
    return uploadPersonDocument(
      context,
      ref,
      owner: 'employee/${employee.id}',
      send: (bytes, name) => actions.updateDocument(employee, bytes, name),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(currentRoleProvider);
    final access = getEmployeeRowAccess(
      actorRole: role,
      employeeRole: employee.role,
      actorId: ref.watch(currentUserProvider)?.id,
      employeeId: employee.id,
    );
    final mayEdit = can(role, AppAction.employeesEdit) && access.canEdit;
    final path = employee.documentPath;
    return PersonDocumentRow(
      personId: employee.id,
      path: path,
      load: () => ref.read(employeeActionsProvider).document(employee.id),
      onUpload: mayEdit ? () => upload(context, ref, employee) : null,
      uploadLocked: ref.watch(isReadOnlyProvider),
    );
  }
}
