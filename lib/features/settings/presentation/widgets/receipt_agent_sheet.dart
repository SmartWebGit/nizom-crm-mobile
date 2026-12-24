import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/settings/domain/receipt_agent.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/providers/settings_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// One printer: its name in the CRM, a test receipt on it, and "Disconnect".
class ReceiptAgentSheet extends ConsumerStatefulWidget {
  const ReceiptAgentSheet({super.key, required this.agent});

  final ReceiptAgent agent;

  static Future<void> show(BuildContext context, ReceiptAgent agent) =>
      showAppSheet<void>(
        context,
        guarded: true,
        builder: (_) => ReceiptAgentSheet(agent: agent),
      );

  @override
  ConsumerState<ReceiptAgentSheet> createState() => _ReceiptAgentSheetState();
}

enum _Busy { rename, test, disconnect }

class _ReceiptAgentSheetState extends ConsumerState<ReceiptAgentSheet> {
  late final _name = TextEditingController(text: widget.agent.name);
  _Busy? _busy;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Runs [action] once at a time, says [done] or the error, and closes the sheet when [close].
  Future<void> _run(
    _Busy kind,
    Future<void> Function() action, {
    required String done,
    required String fallback,
    ToastEvent event = ToastEvent.saved,
    bool close = true,
  }) async {
    if (_busy != null) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = kind);
    try {
      await action();
      messenger.showSuccess(done, event: event);
      if (close) {
        navigator.pop();
        return;
      }
    } on Object catch (error) {
      messenger.showError(formReasonMessage(l10n, error, fallback: fallback));
    }
    if (mounted) setState(() => _busy = null);
  }

  Future<void> _disconnect() async {
    final l10n = context.l10n;
    final sure = await showConfirmDialog(
      context,
      title: l10n.settingsPrinterDisconnectTitle,
      message: l10n.settingsPrinterDisconnectMessage,
      confirmLabel: l10n.settingsPrinterDisconnect,
      danger: true,
    );
    if (!sure || !mounted) return;
    await _run(
      _Busy.disconnect,
      () =>
          ref.read(settingsActionsProvider).disconnectPrinter(widget.agent.id),
      done: l10n.settingsPrinterDisconnected,
      fallback: l10n.settingsPrinterDisconnectError,
      event: ToastEvent.removed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final actions = ref.read(settingsActionsProvider);
    final id = widget.agent.id;
    final name = _name.text.trim();
    const gap = SizedBox(height: AppSpacing.s2);
    return UnsavedSheetGuard(
      values: () => [_name.text],
      isBusy: _busy != null,
      child: AppSheetFrame(
        title: widget.agent.name,
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton(
              label: l10n.settingsPrinterTest,
              icon: LucideIcons.printer,
              variant: AppButtonVariant.outline,
              loading: _busy == _Busy.test,
              locked: isReadOnly,
              onPressed: _busy != null
                  ? null
                  : () => _run(
                      _Busy.test,
                      () => actions.testPrint(id),
                      done: l10n.settingsPrinterTestSent,
                      fallback: l10n.settingsPrinterTestError,
                      close: false,
                    ),
            ),
            gap,
            AppButton(
              label: l10n.settingsPrinterDisconnect,
              variant: AppButtonVariant.dangerOutline,
              loading: _busy == _Busy.disconnect,
              locked: isReadOnly,
              onPressed: _busy != null ? null : _disconnect,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _name,
              label: l10n.settingsPrinterName,
              enabled: _busy == null && !isReadOnly,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.s3),
            AppButton(
              label: l10n.settingsPrinterRename,
              loading: _busy == _Busy.rename,
              locked: isReadOnly,
              onPressed:
                  _busy != null ||
                      name.isEmpty ||
                      name.length > 200 ||
                      name == widget.agent.name
                  ? null
                  : () => _run(
                      _Busy.rename,
                      () => actions.renamePrinter(id, name),
                      done: l10n.settingsPrinterRenamed,
                      fallback: l10n.settingsPrinterRenameError,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
