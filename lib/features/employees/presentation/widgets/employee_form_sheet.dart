import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/gender_label.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/enums/role_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee_form.dart';
import 'package:nizom_crm_mobile/features/employees/domain/employee_roles.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/providers/employee_actions.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/required_chips_field.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';

/// "New employee" and "Edit employee" for the branch's staff: the name, the phone, the role (only
/// below one's own), the gender, the birthday, the email, the address, the years of work, and on an
/// edit the status. A new employee gets a login; the login and password reach them by SMS.
class EmployeeFormSheet extends ConsumerStatefulWidget {
  const EmployeeFormSheet({super.key, this.employee});

  /// The employee to edit; `null` for a new one.
  final Employee? employee;

  static Future<void> create(BuildContext context) =>
      showAppSheet<bool>(context, builder: (_) => const EmployeeFormSheet());

  static Future<void> edit(BuildContext context, Employee employee) =>
      showAppSheet<bool>(
        context,
        builder: (_) => EmployeeFormSheet(employee: employee),
      );

  @override
  ConsumerState<EmployeeFormSheet> createState() => _EmployeeFormSheetState();
}

class _EmployeeFormSheetState extends ConsumerState<EmployeeFormSheet>
    with SheetSubmit<EmployeeFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.employee?.fullName);
  late final _phone = TextEditingController(text: widget.employee?.phone);
  late final _email = TextEditingController(text: widget.employee?.email);
  late final _address = TextEditingController(text: widget.employee?.address);
  late final _experience = TextEditingController(
    text: widget.employee?.experience?.toString(),
  );
  // A new employee with a single allowed role gets it at once.
  late Role? _role =
      widget.employee?.role ??
      EmployeeRoles.below(ref.read(currentRoleProvider)).singleOrNull;
  late Gender? _gender = widget.employee?.gender;
  late DateTime? _birthday = widget.employee?.birthday;
  late GroupStatus? _status = widget.employee?.activeStatus;

  /// The person pressed the button once: an empty gender now says it is missing.
  bool _tried = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    _experience.dispose();
    super.dispose();
  }

  void _edit(VoidCallback change) {
    change();
    clearSubmitError();
  }

  Future<void> _submit(int? centerId) async {
    setState(() => _tried = true);
    final valid = validateForm(_formKey);
    final gender = _gender;
    // An edit sends the whole form: without a status the server would reset it to "active".
    final statusMissing = widget.employee != null && _status == null;
    final role = _role;
    if (!valid || gender == null || role == null || statusMissing) return;
    final form = EmployeeForm(
      fullName: _name.text,
      phone: _phone.text,
      gender: gender,
      birthday: _birthday,
      email: _email.text,
      address: _address.text,
      role: role,
      experience: EmployeeFormRules.parseExperience(_experience.text),
      activeStatus: _status,
    );
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final employee = widget.employee;
    final actions = ref.read(employeeActionsProvider);
    await submitAndClose(() async {
      if (employee == null) {
        await actions.create(form, centerId: centerId);
        messenger.showSuccess(l10n.employeeCreated);
      } else {
        await actions.update(employee.id, form, previousRole: employee.role);
        messenger.showSuccess(l10n.studentSaved);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final employee = widget.employee;
    final isNew = employee == null;
    final centerId = ref.watch(effectiveCenterIdProvider);
    final noBranch = isNew && centerId == null;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly && !noBranch;
    final error = submitError;
    final roles = EmployeeRoles.below(ref.watch(currentRoleProvider));
    const gap = SizedBox(height: AppSpacing.s3);

    return AppSheetFrame(
      title: isNew ? l10n.employeeCreateTitle : l10n.employeeEditTitle,
      subtitle: isNew ? l10n.employeeCreateSubtitle : employee.fullName,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (noBranch) ...[
              AppErrorPlate(message: l10n.employeeNoBranch),
              gap,
            ],
            AppTextField(
              controller: _name,
              label: l10n.studentFormName,
              hint: l10n.employeeFormNameHint,
              enabled: enabled,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              inputFormatters: [
                LengthLimitingTextInputFormatter(EmployeeFormRules.nameMax),
              ],
              onChanged: (_) => clearSubmitError(),
              validator: (value) => EmployeeFormRules.validName(value ?? '')
                  ? null
                  : l10n.studentFormNameInvalid,
            ),
            gap,
            AppTextField(
              controller: _phone,
              label: l10n.fieldPhone,
              hint: '+992',
              prefixIcon: LucideIcons.phone,
              keyboardType: TextInputType.phone,
              enabled: enabled,
              textInputAction: TextInputAction.next,
              onChanged: (_) => clearSubmitError(),
              validator: (value) => EmployeeFormRules.validPhone(value ?? '')
                  ? null
                  : l10n.studentFormPhoneInvalid,
            ),
            gap,
            RequiredChipsField<Role>(
              label: l10n.employeeRole,
              options: [
                for (final role in roles)
                  AppSelectOption(value: role, label: role.label(l10n)),
              ],
              value: _role,
              enabled: enabled,
              onChanged: (role) => _edit(() => _role = role),
              missing: _tried && _role == null,
              missingText: l10n.employeeRoleMissing,
            ),
            gap,
            RequiredChipsField<Gender>(
              label: l10n.fieldGender,
              options: [
                for (final gender in Gender.values)
                  AppSelectOption(value: gender, label: gender.label(l10n)),
              ],
              value: _gender,
              enabled: enabled,
              onChanged: (gender) => _edit(() => _gender = gender),
              missing: _tried && _gender == null,
              missingText: l10n.studentFormGenderMissing,
            ),
            gap,
            AppDatePickerField.birthday(
              label: l10n.fieldBirthday,
              hint: l10n.fieldOptional,
              value: _birthday,
              enabled: enabled,
              // No "Clear date": PUT /Employees keeps a field that is not sent.
              onChanged: (day) => _edit(() => _birthday = day),
            ),
            gap,
            AppTextField(
              controller: _experience,
              label: l10n.mentorExperience,
              hint: l10n.employeeFormExperienceHint,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              enabled: enabled,
              textInputAction: TextInputAction.next,
              onChanged: (_) => clearSubmitError(),
              validator: (value) =>
                  EmployeeFormRules.validExperience(value ?? '')
                  ? null
                  : l10n.employeeFormExperienceInvalid,
            ),
            gap,
            AppTextField(
              controller: _email,
              label: l10n.fieldEmail,
              hint: l10n.fieldOptional,
              keyboardType: TextInputType.emailAddress,
              enabled: enabled,
              textInputAction: TextInputAction.next,
              onChanged: (_) => clearSubmitError(),
              validator: (value) =>
                  EmployeeFormRules.validOptionalEmail(value ?? '')
                  ? null
                  : l10n.studentFormEmailInvalid,
            ),
            gap,
            AppTextField(
              controller: _address,
              label: l10n.fieldAddress,
              hint: l10n.employeeFormAddressHint,
              enabled: enabled,
              inputFormatters: [
                LengthLimitingTextInputFormatter(EmployeeFormRules.addressMax),
              ],
              onChanged: (_) => clearSubmitError(),
              validator: (value) => EmployeeFormRules.validAddress(value ?? '')
                  ? null
                  : l10n.employeeFormAddressInvalid,
            ),
            if (!isNew) ...[
              gap,
              RequiredChipsField<GroupStatus>(
                label: l10n.studentFormStatus,
                options: [
                  for (final status in GroupStatus.values)
                    AppSelectOption(value: status, label: status.label(l10n)),
                ],
                value: _status,
                enabled: enabled,
                onChanged: (status) => _edit(() => _status = status),
                missing: _tried && _status == null,
                missingText: l10n.studentFormStatusMissing,
              ),
            ],
            if (error != null) ...[
              gap,
              AppErrorPlate(
                message: formReasonMessage(
                  l10n,
                  error,
                  fallback: isNew
                      ? l10n.employeeCreateError
                      : l10n.employeeEditError,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: isNew ? l10n.employeeCreateSubmit : l10n.studentSaveSubmit,
              loading: submitting,
              locked: isReadOnly,
              onPressed: noBranch || submitting
                  ? null
                  : () => _submit(centerId),
            ),
          ],
        ),
      ),
    );
  }
}
