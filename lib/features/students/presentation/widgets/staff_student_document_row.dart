import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/people/presentation/upload_person_document.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_document_row.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/student_actions.dart';

/// The student's document: "Open", or "Upload" while there is none (for those who edit students).
class StaffStudentDocumentRow extends ConsumerWidget {
  const StaffStudentDocumentRow({super.key, required this.student});

  final StudentProfileDetail student;

  /// Picks the student's new document from the phone and sends it.
  static Future<void> upload(BuildContext context, WidgetRef ref, int id) {
    final actions = ref.read(studentActionsProvider);
    return uploadPersonDocument(
      context,
      ref,
      owner: 'student/$id',
      send: (bytes, name) => actions.updateDocument(id, bytes, name),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mayEdit = can(ref.watch(currentRoleProvider), AppAction.studentsEdit);
    return PersonDocumentRow(
      personId: student.id,
      path: student.documentPath,
      framed: false,
      load: () => ref.read(studentActionsProvider).document(student.id),
      onUpload: mayEdit ? () => upload(context, ref, student.id) : null,
      uploadLocked: ref.watch(isReadOnlyProvider),
    );
  }
}
