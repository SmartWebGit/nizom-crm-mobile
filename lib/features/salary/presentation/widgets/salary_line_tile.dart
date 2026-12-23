import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_line.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_correction_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_line_text.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_steps.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_line_correction_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_line_warning.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// A line the sum came from: a kind of pay, its group, how much of what, and the money. A tap
/// corrects the money by hand while the month is open; a corrected line shows what was counted, why
/// it was changed and, when the calculation has moved on since, asks what to do.
class SalaryLineTile extends ConsumerWidget {
  const SalaryLineTile({
    super.key,
    required this.recordId,
    required this.line,
    required this.locked,
  });

  final int recordId;
  final PayrollLine line;

  /// The month is approved or paid.
  final bool locked;

  Future<void> _correct(BuildContext context, WidgetRef ref) async {
    final actions = ref.read(salaryCorrectionActionsProvider);
    final saved = await SalaryLineCorrectionSheet.show(
      context,
      recordId: recordId,
      line: line,
    );
    // "Back to the calculated sum" was pressed: its reason is asked after the form is closed, one
    // sheet does not open over another.
    if (saved == false && context.mounted) {
      await revertSalaryLine(context, actions, line);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final counted = line.calculatedAmount;
    final details = line.details(l10n);
    final canCorrect =
        !locked &&
        line.key != null &&
        can(ref.watch(currentRoleProvider), AppAction.financeSalaryAdjust);
    final asks = line.calculationChanged || line.missingFromCalculation;
    return AppTile(
      title: line.title(l10n),
      titleMaxLines: 2,
      subtitle: [
        if (details.isNotEmpty) details,
        if (line.isCorrected)
          if (line.correctionReason case final reason?)
            l10n.salaryLineReason(reason),
      ].join('\n'),
      subtitleMaxLines: 4,
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(formatTjs(line.amount), style: theme.textTheme.titleSmall),
          if (line.isCorrected && counted != null)
            Text(
              formatTjs(counted),
              semanticsLabel: l10n.salaryLineCounted(formatTjs(counted)),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                decoration: TextDecoration.lineThrough,
              ),
            ),
        ],
      ),
      state: asks ? TileState.attention : TileState.normal,
      // Beside the sum the tile leaves its arrow out, and nothing would say that it can be changed.
      showChevron: canCorrect,
      onTap: canCorrect ? () => _correct(context, ref) : null,
      bottom: asks
          ? SalaryLineWarning(line: line, canDecide: canCorrect)
          : null,
    );
  }
}
