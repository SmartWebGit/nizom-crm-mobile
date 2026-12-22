import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom_form.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/providers/classroom_actions.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "New classroom" and "Edit classroom": the name, the seats, what is in it, and on an edit whether
/// new groups may take it (as the web's form). A new room goes to one's own branch; a SuperAdmin's
/// to the branch picked in the profile.
class ClassroomFormSheet extends ConsumerStatefulWidget {
  const ClassroomFormSheet({super.key, this.classroom});

  /// The classroom to edit; `null` for a new one.
  final Classroom? classroom;

  static Future<void> create(BuildContext context) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => const ClassroomFormSheet(),
  );

  static Future<void> edit(BuildContext context, Classroom classroom) =>
      showAppSheet<bool>(
        context,
        guarded: true,
        builder: (_) => ClassroomFormSheet(classroom: classroom),
      );

  @override
  ConsumerState<ClassroomFormSheet> createState() => _ClassroomFormSheetState();
}

class _ClassroomFormSheetState extends ConsumerState<ClassroomFormSheet>
    with SheetSubmit<ClassroomFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.classroom?.name);
  late final _capacity = TextEditingController(
    text: widget.classroom?.capacity?.toString(),
  );
  late final _description = TextEditingController(
    text: widget.classroom?.description,
  );
  late bool _isActive = widget.classroom?.isActive ?? true;

  @override
  void dispose() {
    _name.dispose();
    _capacity.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit(int? centerId) async {
    if (!validateForm(_formKey)) return;
    final form = ClassroomForm(
      name: _name.text,
      description: _description.text,
      capacity: ClassroomFormRules.parseCapacity(_capacity.text),
      isActive: _isActive,
    );
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final classroom = widget.classroom;
    final actions = ref.read(classroomActionsProvider);
    await submitAndClose(() async {
      if (classroom == null) {
        await actions.create(form, centerId: centerId);
        messenger.showSuccess(l10n.classroomsCreated);
      } else {
        await actions.update(classroom.id, form);
        messenger.showSuccess(l10n.studentSaved);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final classroom = widget.classroom;
    final isNew = classroom == null;
    final centerId = ref.watch(effectiveCenterIdProvider);
    final noBranch = isNew && centerId == null;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly && !noBranch;
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => [_name.text, _capacity.text, _description.text, _isActive],
      child: AppSheetFrame(
        title: isNew ? l10n.classroomsCreateTitle : l10n.classroomsEditTitle,
        subtitle: isNew ? null : classroom.name,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (noBranch) ...[
                AppErrorPlate(message: l10n.classroomsNoBranch),
                gap,
              ],
              AppTextField(
                controller: _name,
                label: l10n.classroomsFieldName,
                hint: l10n.classroomsFieldNameHint,
                enabled: enabled,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(ClassroomFormRules.nameMax),
                ],
                onChanged: (_) => clearSubmitError(),
                validator: (value) => ClassroomFormRules.validName(value ?? '')
                    ? null
                    : l10n.classroomsFieldNameMissing,
              ),
              gap,
              AppTextField(
                controller: _capacity,
                label: l10n.classroomsFieldCapacity,
                hint: l10n.fieldOptional,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                enabled: enabled,
                textInputAction: TextInputAction.next,
                onChanged: (_) => clearSubmitError(),
                validator: (value) =>
                    ClassroomFormRules.validCapacity(value ?? '')
                    ? null
                    : l10n.classroomsFieldCapacityInvalid,
              ),
              gap,
              AppTextField(
                controller: _description,
                label: l10n.classroomsFieldDescription,
                hint: l10n.classroomsFieldDescriptionHint,
                enabled: enabled,
                minLines: 2,
                maxLines: 4,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    ClassroomFormRules.descriptionMax,
                  ),
                ],
                onChanged: (_) => clearSubmitError(),
              ),
              if (!isNew) ...[
                gap,
                AppChoiceChips<bool>(
                  label: l10n.filterStatus,
                  options: [
                    AppSelectOption(value: true, label: l10n.classroomsActive),
                    AppSelectOption(
                      value: false,
                      label: l10n.classroomsInactive,
                    ),
                  ],
                  value: _isActive,
                  enabled: enabled,
                  onChanged: (active) {
                    setState(() => _isActive = active);
                    clearSubmitError();
                  },
                ),
              ],
              if (error != null) ...[
                gap,
                AppErrorPlate(
                  message: formReasonMessage(
                    l10n,
                    error,
                    fallback: l10n.classroomsSaveError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: isNew
                    ? l10n.classroomsCreateSubmit
                    : l10n.studentSaveSubmit,
                loading: submitting,
                locked: isReadOnly,
                onPressed: noBranch || submitting
                    ? null
                    : () => _submit(centerId),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
