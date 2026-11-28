import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_type.dart';

/// The small plate that says on which scale a lesson is graded: violet "ЭКЗ · 0–100" for an exam,
/// grey "Обычный · 0–10" for everything else (DESIGN.md, "Журнал"). [short] draws only "ЭКЗ", for
/// the head of a column of the month table.
class JournalTypeBadge extends StatelessWidget {
  const JournalTypeBadge({super.key, required this.type, this.short = false});

  final LessonType type;
  final bool short;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final exam = type == LessonType.exam;
    final pair = exam ? colors.exam : colors.soft(AppTone.neutral);
    final name = exam ? l10n.journalExamBadge : l10n.journalTypeRegular;
    final label = short ? name : '$name · 0–${type.maxGrade.toInt()}';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: pair.background,
        borderRadius: AppRadius.smBorder,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: short ? AppSpacing.s1 : AppSpacing.s1h,
          vertical: AppSpacing.s1 / 2,
        ),
        child: Text(
          label,
          maxLines: 1,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: pair.foreground,
            fontWeight: FontWeight.w800,
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }
}
