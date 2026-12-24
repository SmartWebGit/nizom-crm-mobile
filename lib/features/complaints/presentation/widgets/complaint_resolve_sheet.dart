import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/complaints/presentation/providers/complaint_actions.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// A sheet with one text field: what the check of the complaint found. The server needs 1 to 1000
/// characters; the sheet closes with `true` once the complaint is closed.
class ComplaintResolveSheet extends ConsumerStatefulWidget {
  const ComplaintResolveSheet({super.key, required this.complaintId});

  final int complaintId;

  static Future<bool?> show(BuildContext context, int complaintId) =>
      showAppSheet<bool>(
        context,
        guarded: true,
        builder: (_) => ComplaintResolveSheet(complaintId: complaintId),
      );

  static const maxLength = 1000;

  @override
  ConsumerState<ComplaintResolveSheet> createState() =>
      _ComplaintResolveSheetState();
}

class _ComplaintResolveSheetState extends ConsumerState<ComplaintResolveSheet>
    with SheetSubmit<ComplaintResolveSheet> {
  final _formKey = GlobalKey<FormState>();
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!validateForm(_formKey)) return;
    final actions = ref.read(complaintActionsProvider);
    final note = _note.text.trim();
    await submitAndClose(() => actions.resolve(widget.complaintId, note));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = submitError;
    return UnsavedSheetGuard(
      values: () => [_note.text],
      isBusy: submitting,
      child: AppSheetFrame(
        title: l10n.complaintsResolveTitle,
        footer: AppButton(
          label: l10n.complaintsResolveSubmit,
          loading: submitting,
          locked: isReadOnly,
          onPressed: submitting ? null : _submit,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _note,
                label: l10n.complaintsResolveHint,
                enabled: !submitting && !isReadOnly,
                minLines: 3,
                maxLines: 6,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    ComplaintResolveSheet.maxLength,
                  ),
                ],
                onChanged: (_) => clearSubmitError(),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? l10n.complaintsResolveMissing
                    : null,
              ),
              if (error != null) ...[
                const SizedBox(height: AppSpacing.s3),
                AppErrorPlate(
                  message: formReasonMessage(
                    l10n,
                    error,
                    fallback: l10n.complaintsResolveError,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
