import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// Who did not go through a bulk approval or payout, and the server's reason for each.
class SalaryBulkFailuresSheet extends StatelessWidget {
  const SalaryBulkFailuresSheet({super.key, required this.result});

  final PayrollBulkResult result;

  static Future<void> show(BuildContext context, PayrollBulkResult result) {
    partlyRefusedFeedback();
    return showAppSheet<void>(
      context,
      builder: (_) => SalaryBulkFailuresSheet(result: result),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppSheetFrame(
      title: l10n.salaryBulkFailuresTitle(result.failed),
      subtitle: [
        l10n.salaryBulkDone(result.succeeded, result.requested),
        if (result.succeededNetAmount > 0) formatTjs(result.succeededNetAmount),
      ].join(' · '),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final failure in result.failures) ...[
            AppTile(
              title: failure.name,
              titleMaxLines: 2,
              subtitle: failure.message ?? l10n.salaryBulkNoReason,
              subtitleMaxLines: 5,
              showChevron: false,
            ),
            const SizedBox(height: AppSpacing.s2),
          ],
        ],
      ),
    );
  }
}
