import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/student_membership_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_metrics.dart';

/// The name cell of a student who is not in the group any more: the name muted and, under it, what
/// happened and when ("Left · 12 Nov"). No avatar: the words need its place, and it tells the row
/// from the class at a glance.
class JournalGridFormerCell extends StatelessWidget {
  const JournalGridFormerCell({super.key, required this.student});

  final JournalGridStudent student;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final leftDate = student.leftDate;
    final state = [
      student.membership.label(l10n),
      if (leftDate != null) formatDayMonthShort(l10n, leftDate),
    ].join(' · ');

    return SizedBox(
      width: JournalGridMetrics.nameWidth,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
        child: Semantics(
          label: '${student.name}, $state',
          excludeSemantics: true,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                student.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(color: muted),
              ),
              Text(
                state,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: muted,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
