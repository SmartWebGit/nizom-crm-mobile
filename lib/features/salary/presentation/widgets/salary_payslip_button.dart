import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:share_plus/share_plus.dart';

/// "Payslip (PDF)": asks the server for the PDF and hands it to the phone's share sheet (a viewer, a
/// chat, the files). With [recordId] it is one person's payslip, without it every payslip of the
/// month. Reading is not a change, so a paused subscription does not lock it.
class SalaryPayslipButton extends ConsumerStatefulWidget {
  const SalaryPayslipButton({
    super.key,
    required this.label,
    required this.fileName,
    this.recordId,
  });

  final String label;

  /// The name the file is shared under, with `.pdf`.
  final String fileName;
  final int? recordId;

  @override
  ConsumerState<SalaryPayslipButton> createState() =>
      _SalaryPayslipButtonState();
}

class _SalaryPayslipButtonState extends ConsumerState<SalaryPayslipButton> {
  bool _busy = false;

  Future<void> _share() async {
    if (_busy) return;
    final l10n = context.l10n;
    // Read before the awaits: the toast still shows if the screen is left meanwhile.
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(salaryActionsProvider);
    final id = widget.recordId;
    setState(() => _busy = true);
    try {
      final bytes = id == null
          ? await actions.payslipsPdf()
          : await actions.payslipPdf(id);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'application/pdf')],
          fileNameOverrides: [widget.fileName],
        ),
      );
    } on Object catch (error) {
      messenger.showError(
        error is ApiException &&
                error.kind == ApiErrorKind.notFound &&
                id == null
            ? l10n.salaryPayslipNone
            : formReasonMessage(l10n, error, fallback: l10n.salaryPayslipError),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppButton(
    label: widget.label,
    variant: AppButtonVariant.outline,
    icon: LucideIcons.fileDown,
    loading: _busy,
    onPressed: _share,
  );
}
