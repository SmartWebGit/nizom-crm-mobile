import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/past_edit_reason_field.dart';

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
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenH,
          0,
          AppSpacing.screenH,
          AppSpacing.s4 + keyboard,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.title, style: theme.textTheme.titleMedium),
              if (widget.description != null) ...[
                const SizedBox(height: AppSpacing.s2),
                Text(widget.description!, style: theme.textTheme.bodyMedium),
              ],
              const SizedBox(height: AppSpacing.s4),
              PastEditReasonField(
                controller: _controller,
                autovalidateMode: AutovalidateMode.onUserInteraction,
              ),
              const SizedBox(height: AppSpacing.s4),
              AppButton(
                label: widget.confirmLabel,
                onPressed: _confirm,
                variant: widget.danger
                    ? AppButtonVariant.danger
                    : AppButtonVariant.primary,
              ),
              const SizedBox(height: AppSpacing.s2),
              AppButton(
                label: l10n.cancel,
                variant: AppButtonVariant.text,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
