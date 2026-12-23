import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_notice.dart';

/// What stands between a record and its payout, each with what to do about it: the data changed, the
/// sum is below zero, corrections to look at, lessons nobody marked as held. Nothing when all is
/// well.
class SalaryRecordNotices extends ConsumerWidget {
  const SalaryRecordNotices({super.key, required this.record});

  final PayrollRecord record;

  Future<void> _openLessons(BuildContext context, WidgetRef ref) async {
    // Read before the await: the sums are asked again even if the card is closed meanwhile.
    final actions = ref.read(salaryActionsProvider);
    await context.push(
      AppRoutes.unmarkedLessonsOf(
        mentorId: record.mentorId!,
        month: record.month,
        year: record.year,
      ),
    );
    // Lessons marked there are paid for, so the record has to be counted again.
    actions.reload();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final role = ref.watch(currentRoleProvider);
    final negative = record.netAmount < 0;
    final unmarked = [
      for (final group in record.groups)
        if (group.unconfirmedLessonCount > 0) group,
    ];
    // The list of unmarked lessons stops at yesterday: today's ones are marked in the journal.
    final hasPast = unmarked.any(
      (group) => group.unconfirmedLessonDates.any(isBeforeDushanbeToday),
    );
    final notices = [
      if (record.status == PayrollStatus.draft)
        AppNotice(message: l10n.salaryDraftHint),
      if (record.isStale)
        AppNotice(
          title: l10n.salaryStaleTitle,
          message: l10n.salaryStaleHint,
          icon: LucideIcons.triangleAlert,
          tone: AppTone.warning,
        ),
      if (negative && !record.isLocked)
        AppNotice(
          title: l10n.salaryNegativeTitle(formatTjs(record.netAmount.abs())),
          message: l10n.salaryNegativeHint,
          icon: LucideIcons.triangleAlert,
          tone: AppTone.error,
        ),
      if (record.correctionWarnings > 0)
        AppNotice(
          title: l10n.salaryIssueCorrections(record.correctionWarnings),
          message: l10n.salaryCorrectionsHint,
          icon: LucideIcons.triangleAlert,
          tone: AppTone.warning,
        ),
      if (unmarked.isNotEmpty)
        AppNotice(
          title: l10n.salaryIssueLessons(record.unconfirmedLessonCount),
          message: [
            for (final group in unmarked)
              [
                group.name,
                salaryDays(l10n, group.unconfirmedLessonDates),
              ].where((part) => part.isNotEmpty).join(': '),
            // A closed month does not take them any more.
            if (!record.isLocked) l10n.salaryUnconfirmedHint,
          ].join('\n'),
          icon: LucideIcons.triangleAlert,
          tone: AppTone.warning,
          actionLabel: l10n.salaryUnconfirmedOpen,
          onAction:
              !record.isLocked &&
                  record.isMentor &&
                  hasPast &&
                  role != null &&
                  canAccessPath(role, AppRoutes.unmarkedLessons)
              ? () => _openLessons(context, ref)
              : null,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final notice in notices) ...[
          const SizedBox(height: AppSpacing.s2),
          notice,
        ],
      ],
    );
  }
}
