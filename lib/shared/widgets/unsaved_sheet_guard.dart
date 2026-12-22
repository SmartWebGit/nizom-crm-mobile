import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';

/// Asks before a form sheet with typed data closes by "×", back or a tap outside; a clean form
/// closes at once. Saving closes it past the question. Open the sheet with
/// `showAppSheet(guarded: true)`: a drag down would close it without asking.
class UnsavedSheetGuard extends StatelessWidget {
  const UnsavedSheetGuard({
    super.key,
    required this.isDirty,
    required this.child,
  });

  /// Whether the person would lose something; read at the moment of closing.
  final bool Function() isDirty;
  final Widget child;

  Future<void> _close(BuildContext context) async {
    final navigator = Navigator.of(context);
    if (isDirty()) {
      final l10n = context.l10n;
      final leave = await showConfirmDialog(
        context,
        title: l10n.formLeaveTitle,
        message: l10n.formLeaveMessage,
        confirmLabel: l10n.formLeaveConfirm,
        tone: AppTone.warning,
      );
      if (!leave || !context.mounted) return;
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _close(context);
    },
    child: child,
  );
}
