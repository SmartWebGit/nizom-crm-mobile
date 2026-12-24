import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_forms.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_hours.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/providers/timesheet_providers.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toggle_keys.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// The schedule of an employee: working weekdays, hours a day and the date it starts to count from.
/// A new version, so the months before it stay as they were.
class TimesheetScheduleSheet extends ConsumerStatefulWidget {
  const TimesheetScheduleSheet({super.key, required this.person});

  final TimesheetPerson person;

  static Future<void> show(BuildContext context, TimesheetPerson person) =>
      showAppSheet<bool>(
        context,
        guarded: true,
        builder: (_) => TimesheetScheduleSheet(person: person),
      );

  @override
  ConsumerState<TimesheetScheduleSheet> createState() =>
      _TimesheetScheduleSheetState();
}

class _TimesheetScheduleSheetState extends ConsumerState<TimesheetScheduleSheet>
    with SheetSubmit<TimesheetScheduleSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _hours = TextEditingController(
    text: widget.person.hoursPerDay == null
        ? '8'
        : formatHours(widget.person.hoursPerDay!),
  );
  late Set<Weekday> _days = {...widget.person.workDays};
  // The first day of the month on screen: earlier months keep the old schedule.
  late DateTime _from = ref.read(reportMonthProvider);
  bool _tried = false;

  @override
  void dispose() {
    _hours.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _tried = true);
    if (!validateForm(_formKey) || _days.isEmpty) return invalidFormFeedback();
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(timesheetActionsProvider);
    final form = TimesheetScheduleForm(
      workDays: _days,
      hoursPerDay: TimesheetRules.parseHours(_hours.text)!,
      effectiveFrom: _from,
    );
    await submitAndClose(() async {
      await actions.setSchedule(widget.person.employeeUserId!, form);
      messenger.showSuccess(l10n.timesheetScheduleSaved);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);
    return UnsavedSheetGuard(
      values: () => [
        for (final day in Weekday.values) _days.contains(day),
        _hours.text,
        _from,
      ],
      isBusy: submitting,
      child: AppSheetFrame(
        title: l10n.timesheetScheduleTitle,
        subtitle: widget.person.fullName,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppLabeledField(
                label: l10n.timesheetScheduleDays,
                enabled: enabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppToggleKeys<Weekday>(
                      options: [
                        for (final day in Weekday.values)
                          AppSelectOption(
                            value: day,
                            label: day.shortLabel(l10n),
                          ),
                      ],
                      value: _days,
                      enabled: enabled,
                      onChanged: (days) => setState(() {
                        _days = days;
                        clearSubmitError();
                      }),
                    ),
                    if (_tried && _days.isEmpty) ...[
                      const SizedBox(height: AppSpacing.s1),
                      Text(
                        l10n.timesheetScheduleDaysMissing,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              gap,
              AppTextField(
                controller: _hours,
                label: l10n.timesheetScheduleHours,
                hint: '8',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                enabled: enabled,
                onChanged: (_) => clearSubmitError(),
                validator: (value) =>
                    TimesheetRules.validScheduleHours(value ?? '')
                    ? null
                    : l10n.timesheetScheduleHoursInvalid,
              ),
              gap,
              AppDatePickerField(
                label: l10n.timesheetScheduleFrom,
                value: _from,
                enabled: enabled,
                onChanged: (day) => setState(() {
                  _from = day;
                  clearSubmitError();
                }),
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(
                l10n.timesheetScheduleHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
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
