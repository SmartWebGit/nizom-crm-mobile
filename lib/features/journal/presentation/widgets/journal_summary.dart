import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_counts.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// Attendance of the lesson at a glance: a bar split by status and five counters under it. The
/// numbers carry the meaning, the bar only repeats it, so no status rests on color alone.
class JournalSummary extends StatelessWidget {
  const JournalSummary({super.key, required this.counts});

  final JournalCounts counts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final l10n = context.l10n;

    final segments = [
      (
        counts.present,
        colors.success,
        colors.successText,
        l10n.journalCountPresent,
      ),
      (counts.absent, scheme.error, colors.errorText, l10n.journalCountAbsent),
      (counts.late, colors.warning, colors.warningText, l10n.journalCountLate),
      (
        counts.excused,
        colors.neutral,
        colors.neutralText,
        l10n.journalCountExcused,
      ),
      (
        counts.unmarked,
        colors.muted,
        scheme.onSurfaceVariant,
        l10n.journalCountUnmarked,
      ),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: AppRadius.smBorder,
              child: SizedBox(
                height: AppSpacing.s2,
                child: counts.total == 0
                    ? ColoredBox(color: colors.muted)
                    : Row(
                        children: [
                          for (final (count, color, _, _) in segments)
                            if (count > 0)
                              Expanded(
                                flex: count,
                                child: ColoredBox(color: color),
                              ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (count, _, textColor, label) in segments)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '$count',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: textColor,
                        ),
                      ),
                      Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
