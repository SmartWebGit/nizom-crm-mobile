import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_actions.dart';
import 'package:nizom_crm_mobile/features/people/presentation/upload_person_document.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_document_row.dart';

/// The teacher's document: "Open", or "Upload" while there is none (for those who edit teachers).
class MentorDocumentRow extends ConsumerWidget {
  const MentorDocumentRow({
    super.key,
    required this.mentor,
    this.framed = true,
  });

  final MentorProfile mentor;
  final bool framed;

  /// Picks the teacher's new document from the phone and sends it.
  static Future<void> upload(BuildContext context, WidgetRef ref, int id) {
    final actions = ref.read(mentorActionsProvider);
    return uploadPersonDocument(
      context,
      ref,
      owner: 'mentor/$id',
      send: (bytes, name) => actions.updateDocument(id, bytes, name),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mayEdit = can(ref.watch(currentRoleProvider), AppAction.mentorsEdit);
    return PersonDocumentRow(
      personId: mentor.id,
      path: mentor.documentPath,
      framed: framed,
      load: () => ref.read(mentorActionsProvider).document(mentor.id),
      onUpload: mayEdit ? () => upload(context, ref, mentor.id) : null,
      uploadLocked: ref.watch(isReadOnlyProvider),
    );
  }
}
