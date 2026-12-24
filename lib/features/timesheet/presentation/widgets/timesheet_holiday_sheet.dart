import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/providers/timesheet_providers.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// A holiday of the branch: a date inside the shown month and a name.
class TimesheetHolidaySheet extends ConsumerStatefulWidget {
  const TimesheetHolidaySheet({
    super.key,
    required this.year,
    required this.month,
  });

  final int year;
  final int month;

  static Future<void> show(
    BuildContext context, {
    required int year,
    required int month,
  }) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => TimesheetHolidaySheet(year: year, month: month),
  );

  @override
  ConsumerState<TimesheetHolidaySheet> createState() =>
      _TimesheetHolidaySheetState();
}

class _TimesheetHolidaySheetState extends ConsumerState<TimesheetHolidaySheet>
    with SheetSubmit<TimesheetHolidaySheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  late DateTime _date = DateTime(widget.year, widget.month);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!validateForm(_formKey)) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(timesheetActionsProvider);
    await submitAndClose(() async {
      await actions.addHoliday(_date, _name.text);
      messenger.showSuccess(l10n.timesheetHolidayAdded);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);
    return UnsavedSheetGuard(
      values: () => [_date, _name.text],
      isBusy: submitting,
      child: AppSheetFrame(
        title: l10n.timesheetHolidayAdd,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppDatePickerField(
                label: l10n.timesheetHolidayDate,
                value: _date,
                minDate: DateTime(widget.year, widget.month),
                maxDate: DateTime(widget.year, widget.month + 1, 0),
                enabled: enabled,
                onChanged: (day) => setState(() {
                  _date = day;
                  clearSubmitError();
                }),
              ),
              gap,
              AppTextField(
                controller: _name,
                label: l10n.timesheetHolidayName,
                hint: l10n.timesheetHolidayNameHint,
                enabled: enabled,
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
                onChanged: (_) => clearSubmitError(),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? l10n.timesheetHolidayNameMissing
                    : null,
              ),
              if (error != null) ...[
                gap,
                AppErrorPlate(
                  message: formReasonMessage(
                    l10n,
                    error,
                    fallback: l10n.timesheetActionError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: l10n.timesheetSave,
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
