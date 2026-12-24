import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/past_edit_reason_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// Asks for the reason of a change to the past and returns it, trimmed. Returns `null` when the user
/// closes the sheet without confirming. Use it where the reason is the only thing to type, e.g.
/// cancelling a past lesson; a form that has other fields puts [PastEditReasonField] in itself.
Future<String?> showPastEditReasonSheet(
  BuildContext context, {
  required String title,
  String? description,
  required String confirmLabel,
  bool danger = false,
}) {
  return showAppSheet<String>(
    context,
    guarded: true,
    builder: (_) => PastEditReasonSheet(
      title: title,
      description: description,
      confirmLabel: confirmLabel,
      danger: danger,
    ),
  );
}

/// The sheet behind [showPastEditReasonSheet]. It keeps the reason text in its own state and
/// disposes of it when closed.
class PastEditReasonSheet extends StatefulWidget {
  const PastEditReasonSheet({
    super.key,
    required this.title,
    required this.confirmLabel,
    this.description,
    this.danger = false,
  });

  final String title;
  final String? description;
  final String confirmLabel;

  /// Paints the confirm button red (an irreversible action such as a cancellation).
  final bool danger;

  @override
  State<PastEditReasonSheet> createState() => _PastEditReasonSheetState();
}

class _PastEditReasonSheetState extends State<PastEditReasonSheet> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    if (!validateForm(_formKey)) return;
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) => UnsavedSheetGuard(
    values: () => [_controller.text],
    child: AppSheetFrame(
      title: widget.title,
      subtitle: widget.description,
      footer: AppButton(
        label: widget.confirmLabel,
        onPressed: _confirm,
        variant: widget.danger
            ? AppButtonVariant.danger
            : AppButtonVariant.primary,
      ),
      child: Form(
        key: _formKey,
        child: PastEditReasonField(
          controller: _controller,
          autovalidateMode: AutovalidateMode.onUserInteraction,
        ),
      ),
    ),
  );
}
