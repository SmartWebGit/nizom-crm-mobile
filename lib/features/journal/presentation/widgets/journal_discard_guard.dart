import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';

/// Call before anything that leaves the lesson on screen (another lesson, another month, the
/// back button). Returns `true` when it is fine to go: nothing is unsaved, or the person agreed
/// to lose it. Agreeing drops the changes right here: the screen may stay alive (another section
/// of the bottom bar keeps it), so leaving alone would not. Changes that wait in the offline queue
/// are safe and are neither asked about nor dropped.
Future<bool> confirmDiscardJournalChanges(
  BuildContext context,
  WidgetRef ref,
  int groupId,
) async {
  final lesson = ref.read(journalActiveLessonProvider(groupId)).valueOrNull;
  if (lesson == null) return true;
  final provider = journalDraftProvider((
    groupId: groupId,
    lessonId: lesson.id,
  ));
  final draft = ref.read(provider);
  if (!draft.isDirty || draft.queued) return true;

  final l10n = context.l10n;
  final agreed = await showConfirmDialog(
    context,
    title: l10n.journalDiscardTitle,
    message: l10n.journalDiscardMessage,
    confirmLabel: l10n.journalDiscardConfirm,
    danger: true,
  );
  if (agreed && context.mounted) ref.read(provider.notifier).discard();
  return agreed;
}
