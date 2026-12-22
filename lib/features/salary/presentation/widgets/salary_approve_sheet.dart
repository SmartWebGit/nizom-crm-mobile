import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';

/// Approving a payout with dirams: round it to whole somoni (the default, branches pay no dirams)
/// or keep it exact. Asked only when the two differ.
class SalaryApproveSheet extends StatefulWidget {
  const SalaryApproveSheet({
    super.key,
    required this.netAmount,
    required this.roundedNetAmount,
    required this.title,
    this.message,
  });

  /// The payout as calculated: of one record, or the sum of several.
  final num netAmount;
  final num roundedNetAmount;
  final String title;

  /// Something to know before approving.
  final String? message;

  /// `true`: keep the exact sum; `false`: round it; `null`: closed without approving.
  static Future<bool?> show(
    BuildContext context, {
    required num netAmount,
    required num roundedNetAmount,
    required String title,
    String? message,
  }) => showAppSheet<bool>(
    context,
    builder: (_) => SalaryApproveSheet(
      netAmount: netAmount,
      roundedNetAmount: roundedNetAmount,
      title: title,
      message: message,
    ),
  );

  @override
  State<SalaryApproveSheet> createState() => _SalaryApproveSheetState();
}

class _SalaryApproveSheetState extends State<SalaryApproveSheet> {
  bool _exact = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final message = widget.message;
    return AppSheetFrame(
      title: widget.title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (message != null) ...[
            Text(message, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.s4),
          ],
          // Short pills and the sum on its own line: a sum inside a pill would be cut off on a
          // narrow phone.
          AppChoiceChips<bool>(
            label: l10n.salaryApproveChoice,
            options: [
              AppSelectOption(value: false, label: l10n.salaryApproveRounded),
              AppSelectOption(value: true, label: l10n.salaryApproveExact),
            ],
            value: _exact,
            onChanged: (exact) => setState(() => _exact = exact),
          ),
          const SizedBox(height: AppSpacing.s3),
          FinanceLine(
            label: l10n.payslipToPay,
            value: formatTjs(
              _exact ? widget.netAmount : widget.roundedNetAmount,
            ),
            strong: true,
          ),
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: l10n.salaryApprove,
            onPressed: () => Navigator.of(context).pop(_exact),
          ),
        ],
      ),
    );
  }
}
