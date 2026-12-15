import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:share_plus/share_plus.dart';

/// "Excel": asks the server for the file of what is on screen ([load]) and hands it to the system
/// "Share" sheet, from where it is opened or saved (as the payslip PDF). One tap, one file: a second
/// tap while the file comes is ignored.
class ExcelShareButton extends StatefulWidget {
  const ExcelShareButton({super.key, required this.load});

  final Future<ExcelFile> Function() load;

  @override
  State<ExcelShareButton> createState() => _ExcelShareButtonState();
}

class _ExcelShareButtonState extends State<ExcelShareButton> {
  bool _busy = false;

  Future<void> _share() async {
    if (_busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final file = await widget.load();
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(file.bytes, mimeType: ExcelFile.mimeType)],
          fileNameOverrides: [file.fileName],
        ),
      );
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: context.l10n.reportsExcel,
      icon: LucideIcons.fileSpreadsheet,
      variant: AppButtonVariant.outline,
      size: AppButtonSize.small,
      expanded: false,
      loading: _busy,
      onPressed: _busy ? null : _share,
    );
  }
}
