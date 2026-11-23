import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_status.dart';

/// One day in the lesson strip: the weekday over the date, and a check mark when the lesson has
/// been held (the check is an icon, so the status never rests on color alone).
class JournalLessonChip extends StatelessWidget {
  const JournalLessonChip({
    super.key,
    required this.lesson,
    required this.selected,
    required this.onTap,
  });

  final JournalLesson lesson;
  final bool selected;
  final VoidCallback onTap;

  static const double width = 56;
  static const double height = 64;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final l10n = context.l10n;

    final weekday = lesson.weekday?.shortLabel(l10n) ?? '';
    final day = lesson.date?.day.toString() ?? '';
    final held = lesson.status == LessonStatus.held;
    final foreground = selected ? colors.primaryText : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: held
          ? '$weekday $day, ${l10n.journalLessonHeld}'
          : '$weekday $day',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? colors.primarySoft : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdBorder,
          side: BorderSide(
            color: selected ? scheme.primary : colors.inputBorder,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      weekday,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: foreground,
                      ),
                    ),
                    Text(
                      day,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: selected
                            ? colors.primaryText
                            : scheme.onSurface,
                      ),
                    ),
                  ],
                ),
                if (held)
                  Positioned(
                    top: AppSpacing.s1,
                    right: AppSpacing.s1,
                    child: Icon(
                      Icons.check_circle,
                      size: 14,
                      color: colors.successText,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
