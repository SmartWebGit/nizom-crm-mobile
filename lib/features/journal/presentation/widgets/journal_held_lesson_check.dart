import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// "[x] Mon, 16 Nov": one lesson to mark, as a row of the kit. An exam or a test says so.
/// A past lesson in the "mark as held" sheet: a check box, the day and, for a lesson that is not
/// regular, its type.
class JournalHeldLessonCheck extends StatelessWidget {
  const JournalHeldLessonCheck({
    super.key,
    required this.lesson,
    required this.checked,
    required this.onTap,
  });

  final JournalLesson lesson;
  final bool checked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final date = lesson.date;
    final weekday = lesson.weekday?.shortLabel(l10n);

    return Semantics(
      checked: checked,
      child: AppTile(
        title: [
          ?weekday,
          if (date != null) formatDayMonthShort(l10n, date),
        ].join(', '),
        subtitle: lesson.type == LessonType.regular
            ? null
            : lesson.type.label(l10n),
        leading: Icon(
          checked ? LucideIcons.squareCheck : LucideIcons.square,
          color: checked
              ? colors.primaryFill
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        trailing: const SizedBox.shrink(),
        onTap: onTap,
      ),
    );
  }
}
