import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_editable.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_add_lesson_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_cancel_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_lesson_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// The topic and homework of the lesson as one row over the summary (DESIGN.md, "Журнал · день").
/// Nothing typed yet: the "attention" row "Topic and homework are empty · Tap to fill in". Filled:
/// the topic, and the homework under it. A tap opens the lesson sheet ([JournalLessonSheet]); no
/// field is open on the day screen itself.
///
/// The row shows the draft text when the mentor changed it, else the text from the server.
class JournalTopicTile extends ConsumerWidget {
  const JournalTopicTile({super.key, required this.groupId, required this.day});

  final int groupId;
  final JournalDay day;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final result = await JournalLessonSheet.show(
      context,
      groupId: groupId,
      day: day,
    );
    if (result == null || !context.mounted) return;
    switch (result) {
      case JournalLessonSheetResult.addLesson:
        await JournalAddLessonSheet.show(context, groupId: groupId);
      case JournalLessonSheetResult.cancelLesson:
        await cancelJournalLesson(context, ref, groupId: groupId, day: day);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final key = (groupId: groupId, lessonId: day.lessonId);
    final draft = ref.watch(journalDraftProvider(key));
    final editable = isJournalEditable(ref, day);

    final topic = _text(draft.topic ?? day.topic);
    final homework = _text(draft.homework ?? day.homework);
    final empty = topic == null && homework == null;

    final colors = context.appColors;
    if (empty && editable) {
      return AppTile(
        title: l10n.journalTopicMissingTitle,
        subtitle: l10n.journalTopicMissingHint,
        state: TileState.attention,
        leading: AppIconSquare(
          size: AppIconSquareSize.dense,
          icon: LucideIcons.notebookPen,
          background: colors.warningFill,
          foreground: colors.onWarning,
        ),
        onTap: () => _open(context, ref),
      );
    }

    return AppTile(
      title: topic ?? l10n.journalNoTopic,
      subtitle: homework == null
          ? l10n.journalNoHomework
          : l10n.journalHomeworkLine(homework),
      titleMaxLines: 2,
      leading: AppIconSquare(
        size: AppIconSquareSize.dense,
        icon: LucideIcons.bookOpen,
        background: colors.primarySoft,
        foreground: colors.primaryText,
      ),
      onTap: () => _open(context, ref),
    );
  }

  static String? _text(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }
}
