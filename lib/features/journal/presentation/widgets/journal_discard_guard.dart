import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';

/// Call before anything that leaves the lesson on screen (another lesson, another month, the
/// back button). Returns `true` when it is fine to go: nothing is unsaved, or the person agreed
/// to lose it.
Future<bool> confirmDiscardJournalChanges(
  BuildContext context,
  WidgetRef ref,
  int groupId,
) async {
  final lesson = ref.read(journalActiveLessonProvider(groupId)).valueOrNull;
  if (lesson == null) return true;
  final draft = ref.read(
    journalDraftProvider((groupId: groupId, lessonId: lesson.id)),
  );
  if (!draft.isDirty) return true;

  final l10n = context.l10n;
  return showConfirmDialog(
    context,
    title: l10n.journalDiscardTitle,
    message: l10n.journalDiscardMessage,
    confirmLabel: l10n.journalDiscardConfirm,
    danger: true,
  );
}
