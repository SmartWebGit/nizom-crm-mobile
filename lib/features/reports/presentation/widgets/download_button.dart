import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/network/server_file.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/share_server_file.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_menu.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// A kind of file to download: its name in the menu and what asks the server for it.
typedef DownloadChoice = ({
  String label,
  IconData icon,
  Future<ServerFile> Function() load,
});

/// "Download" in the header of a report (web `ReportDownloadMenu`): one kind of file comes at once,
/// several are offered in a menu. The file goes to the system "Share" sheet; while it is on its way
/// the key spins and does not take a second tap.
class DownloadButton extends StatefulWidget {
  const DownloadButton({super.key, required this.choices});

  final List<DownloadChoice> choices;

  @override
  State<DownloadButton> createState() => _DownloadButtonState();
}

class _DownloadButtonState extends State<DownloadButton> {
  bool _busy = false;

  Future<void> _open(BuildContext anchor) async {
    final choices = widget.choices;
    final picked = choices.length == 1
        ? choices.single
        : await showAppMenu<DownloadChoice>(
            anchor,
            items: [
              for (final choice in choices)
                AppMenuItem(
                  value: choice,
                  label: choice.label,
                  icon: choice.icon,
                ),
            ],
          );
    if (picked != null && mounted) await _share(picked);
  }

  Future<void> _share(DownloadChoice choice) async {
    if (_busy) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await shareServerFile(await choice.load());
    } on Object catch (error) {
      messenger.showError(errorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Builder(
    builder: (anchor) => AppIconButton(
      icon: LucideIcons.download,
      tooltip: context.l10n.reportsDownload,
      loading: _busy,
      onPressed: () => _open(anchor),
    ),
  );
}
