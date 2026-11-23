import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

import 'journal_student_row.dart';

/// Captions over the rows: Student, Attendance, Grade. Same column widths as [JournalStudentRow].
class JournalColumnsHeader extends StatelessWidget {
  const JournalColumnsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final style = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    Widget caption(String text, {TextAlign align = TextAlign.center}) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: align,
      style: style,
    );

    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            if (JournalStudentRow.showsAvatar(constraints.maxWidth))
              const SizedBox(width: JournalStudentRow.avatarSlot),
            Expanded(
              child: caption(l10n.journalColStudent, align: TextAlign.start),
            ),
            const SizedBox(width: AppSpacing.s2),
            SizedBox(
              width: JournalStudentRow.attendanceWidth,
              child: caption(l10n.studentAttendance),
            ),
            const SizedBox(width: AppSpacing.s3),
            SizedBox(
              width: JournalStudentRow.gradeWidth,
              child: caption(l10n.gradeLabel),
            ),
          ],
        ),
      ),
    );
  }
}
