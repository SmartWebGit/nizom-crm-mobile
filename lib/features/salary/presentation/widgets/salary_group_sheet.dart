import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_group.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_group_student_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/info_item.dart';

/// What the percent and the pay per group of one group are made of: the money due and paid, the
/// teacher's lessons and hours, and each student. A tap on a student opens their card.
class SalaryGroupSheet extends ConsumerWidget {
  const SalaryGroupSheet({super.key, required this.group});

  final PayrollGroup group;

  static Future<void> show(BuildContext context, PayrollGroup group) async {
    final studentId = await showAppSheet<int>(
      context,
      builder: (_) => SalaryGroupSheet(group: group),
    );
    // After the sheet is gone: the card opens over the record, and "‹" comes back to it.
    if (studentId == null || !context.mounted) return;
    await context.push(AppRoutes.studentCard(studentId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final role = ref.watch(currentRoleProvider);
    final about = group.about(l10n);
    // Every lesson day: the pay is counted by them, so none is folded into "and 3 more".
    final days = salaryDays(l10n, group.lessonDates, limit: 31);
    const gap = SizedBox(height: AppSpacing.s2);
    return AppSheetFrame(
      title: group.name,
      subtitle: about.isEmpty ? null : about,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FinanceLine(
            label: l10n.salaryGroupCollected(
              formatTjs(group.actualCollected),
              formatTjs(group.expectedAmount),
            ),
            value: '${group.collectionPercentage.round()}%',
          ),
          if (group.totalLessonsInGroup > 0)
            FinanceLine(
              label: l10n.salaryGroupLessons,
              value: l10n.salaryLineOf(
                '${group.lessonsTaughtByMentor}',
                '${group.totalLessonsInGroup}',
              ),
            ),
          if (group.calculatedHours > 0)
            FinanceLine(
              label: l10n.salaryGroupHours,
              value: formatAmountInput(group.calculatedHours),
            ),
          if (days.isNotEmpty) ...[
            gap,
            InfoItem(label: l10n.salaryGroupDates, value: days),
          ],
          const SizedBox(height: AppSpacing.s3),
          for (final (index, student) in group.students.indexed) ...[
            if (index > 0) gap,
            SalaryGroupStudentTile(
              student: student,
              onTap:
                  role != null &&
                      canAccessPath(
                        role,
                        AppRoutes.studentCard(student.studentId),
                      )
                  ? () => Navigator.of(context).pop(student.studentId)
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}
