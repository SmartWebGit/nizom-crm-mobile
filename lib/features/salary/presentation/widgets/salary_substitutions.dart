import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_substitution.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Who taught instead of whom this month. The pay already goes to who held the lesson; the list is
/// there because a branch may have agreed otherwise.
class SalarySubstitutions extends StatelessWidget {
  const SalarySubstitutions({super.key, required this.items});

  final List<PayrollSubstitution> items;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const gap = SizedBox(height: AppSpacing.s2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(
          label: '${l10n.salarySubstitutionsTitle} · ${items.length}',
        ),
        gap,
        for (final item in items) ...[
          AppTile(
            title: [
              if (item.date case final date?) formatDayMonthShort(l10n, date),
              item.groupName,
            ].join(' · '),
            titleMaxLines: 2,
            subtitle: item.coversOther
                ? l10n.todaySubstitutionFor(item.otherMentorName)
                : l10n.salarySubstitutionBy(item.otherMentorName),
            leading: Icon(
              LucideIcons.arrowLeftRight,
              size: 18,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            bottom: item.isUnplanned || !item.isHeld
                ? Wrap(
                    spacing: AppSpacing.s1h,
                    runSpacing: AppSpacing.s1h,
                    children: [
                      if (item.isUnplanned)
                        StatusBadge(
                          label: l10n.journalLessonUnplanned,
                          tone: StatusTone.info,
                        ),
                      if (!item.isHeld)
                        StatusBadge(
                          label: l10n.journalNotHeld,
                          tone: StatusTone.warning,
                        ),
                    ],
                  )
                : null,
          ),
          gap,
        ],
        AppFormHint(l10n.salarySubstitutionsHint),
      ],
    );
  }
}
