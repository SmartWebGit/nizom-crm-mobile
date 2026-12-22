import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/past_edit_reason_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';

/// Cancels the lesson [day] of [groupId] after the person agreed: the lesson and its cells go. A
/// past lesson asks for a reason, which goes to the activity log; any other asks "Are you sure?".
/// The strip then opens the default lesson, since this one is gone. Returns `true` when cancelled.
Future<bool> cancelJournalLesson(
  BuildContext context,
  WidgetRef ref, {
  required int groupId,
  required JournalDay day,
}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);

  String? reason;
  if (isBeforeDushanbeToday(day.date)) {
    reason = await showPastEditReasonSheet(
      context,
      title: l10n.journalCancelPastLessonTitle,
      description: l10n.journalCancelPastLessonDesc,
      confirmLabel: l10n.journalCancelLessonButton,
      danger: true,
    );
    if (reason == null) return false;
  } else {
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.journalCancelLessonTitle,
      message: l10n.journalCancelLessonDesc,
      confirmLabel: l10n.journalCancelLessonButton,
      danger: true,
    );
    if (!confirmed) return false;
  }

  try {
    await ref.read(journalActionsProvider).cancelLesson((
      groupId: groupId,
      lessonId: day.lessonId,
    ), reason: reason);
    messenger.showSuccess(
      l10n.journalLessonCancelled,
      event: ToastEvent.removed,
    );
    return true;
  } on Object catch (error) {
    messenger.showError(errorMessage(l10n, error));
    return false;
  }
}
