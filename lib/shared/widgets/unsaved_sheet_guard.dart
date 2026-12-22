import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';

/// Asks before a form sheet with typed data closes by "×", back or a tap outside; a clean form
/// closes at once, and nothing closes it while [isBusy]: a refusal would lose the data with it.
/// Saving closes it past the question. Open the sheet with `showAppSheet(guarded: true)`: a drag
/// down would close it without asking.
class UnsavedSheetGuard extends StatefulWidget {
  const UnsavedSheetGuard({
    super.key,
    required this.values,
    required this.child,
    this.isBusy = false,
  });

  /// Everything the person can change in the form. What it returns when the form opens is what
  /// "nothing typed" means; a list is compared item by item.
  final List<Object?> Function() values;

  /// A request with the form's data is on its way.
  final bool isBusy;
  final Widget child;

  @override
  State<UnsavedSheetGuard> createState() => _UnsavedSheetGuardState();
}

class _UnsavedSheetGuardState extends State<UnsavedSheetGuard> {
  late final List<Object?> _opened;

  @override
  void initState() {
    super.initState();
    _opened = widget.values();
  }

  Future<void> _close() async {
    if (widget.isBusy) return;
    final navigator = Navigator.of(context);
    if (!listEquals(_opened, widget.values())) {
      final l10n = context.l10n;
      final leave = await showConfirmDialog(
        context,
        title: l10n.formLeaveTitle,
        message: l10n.formLeaveMessage,
        confirmLabel: l10n.formLeaveConfirm,
        tone: AppTone.warning,
      );
      if (!leave || !mounted) return;
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _close();
    },
    child: widget.child,
  );
}
