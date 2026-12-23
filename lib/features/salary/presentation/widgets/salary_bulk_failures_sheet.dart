import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_failures.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// Who did not go through a step for many people at once, and the server's reason for each: a bulk
/// approval or payout, or "count everyone".
class SalaryBulkFailuresSheet extends StatelessWidget {
  const SalaryBulkFailuresSheet({
    super.key,
    required this.title,
    required this.subtitle,
    required this.failures,
  });

  final String title;
  final String subtitle;
  final List<PayrollFailure> failures;

  /// After "approve" and "pay": how many went through, for how much, and who did not.
  static Future<void> show(BuildContext context, PayrollBulkResult result) {
    final l10n = context.l10n;
    return _open(
      context,
      title: l10n.salaryBulkFailuresTitle(result.failed),
      subtitle: [
        l10n.salaryBulkDone(result.succeeded, result.requested),
        if (result.succeededNetAmount > 0) formatTjs(result.succeededNetAmount),
      ].join(' · '),
      failures: result.failures,
    );
  }

  /// After "count everyone": the others are counted, these are not.
  static Future<void> showUncounted(
    BuildContext context,
    List<PayrollFailure> failures,
  ) {
    final l10n = context.l10n;
    return _open(
      context,
      title: l10n.salaryCalcFailuresTitle(failures.length),
      subtitle: l10n.salaryCalcFailuresHint,
      failures: failures,
    );
  }

  static Future<void> _open(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<PayrollFailure> failures,
  }) {
    partlyRefusedFeedback();
    return showAppSheet<void>(
      context,
      builder: (_) => SalaryBulkFailuresSheet(
        title: title,
        subtitle: subtitle,
        failures: failures,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppSheetFrame(
      title: title,
      subtitle: subtitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final failure in failures) ...[
            AppTile(
              title: failure.name,
              titleMaxLines: 2,
              subtitle: failure.message ?? context.l10n.salaryBulkNoReason,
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
