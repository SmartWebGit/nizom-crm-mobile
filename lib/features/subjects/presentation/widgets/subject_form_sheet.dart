import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/subjects/domain/subject.dart';
import 'package:nizom_crm_mobile/features/subjects/presentation/providers/subjects_providers.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "New subject" and "Rename subject": one name field. A name the branch already has comes back
/// from the server and shows above the button.
class SubjectFormSheet extends ConsumerStatefulWidget {
  const SubjectFormSheet({super.key, this.subject});

  /// The subject to rename; `null` for a new one.
  final Subject? subject;

  static Future<void> create(BuildContext context) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => const SubjectFormSheet(),
  );

  static Future<void> rename(BuildContext context, Subject subject) =>
      showAppSheet<bool>(
        context,
        guarded: true,
        builder: (_) => SubjectFormSheet(subject: subject),
      );

  @override
  ConsumerState<SubjectFormSheet> createState() => _SubjectFormSheetState();
}

class _SubjectFormSheetState extends ConsumerState<SubjectFormSheet>
    with SheetSubmit<SubjectFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.subject?.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!validateForm(_formKey)) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final subject = widget.subject;
    final name = _name.text.trim();
    final actions = ref.read(subjectActionsProvider);
    await submitAndClose(() async {
      if (subject == null) {
        await actions.create(name);
        messenger.showSuccess(l10n.subjectsCreated);
      } else {
        await actions.rename(subject.id, name);
        messenger.showSuccess(l10n.studentSaved);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subject = widget.subject;
    final isNew = subject == null;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = submitError;

    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => [_name.text],
      child: AppSheetFrame(
        title: isNew ? l10n.subjectsCreateTitle : l10n.subjectsRenameTitle,
        subtitle: isNew ? null : subject.name,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _name,
                label: l10n.subjectsFieldName,
                hint: l10n.subjectsFieldNameHint,
                enabled: !submitting && !isReadOnly,
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(SubjectRules.nameMax),
                ],
                onChanged: (_) => clearSubmitError(),
                onSubmitted: (_) => _submit(),
                validator: (value) => SubjectRules.validName(value ?? '')
                    ? null
                    : l10n.subjectsFieldNameMissing,
              ),
              if (error != null) ...[
                const SizedBox(height: AppSpacing.s3),
                AppErrorPlate(
                  message: formReasonMessage(
                    l10n,
                    error,
                    fallback: l10n.subjectsSaveError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: isNew
                    ? l10n.subjectsCreateSubmit
                    : l10n.studentSaveSubmit,
                loading: submitting,
                locked: isReadOnly,
                onPressed: submitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
