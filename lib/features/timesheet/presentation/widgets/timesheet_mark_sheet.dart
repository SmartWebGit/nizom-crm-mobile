import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/timesheet_day_status.dart';
import 'package:nizom_crm_mobile/core/enums/timesheet_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_forms.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_hours.dart';
import 'package:nizom_crm_mobile/features/timesheet/domain/timesheet_month.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/providers/timesheet_providers.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_range_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// What the form does with the days: marks them as not worked, as worked, or takes the marks off.
enum _Mode { absent, worked, clear }

/// Marks a range of days of an employee. One request carries the whole range (up to 62 days), so a
/// sick week is one sheet and one tap.
class TimesheetMarkSheet extends ConsumerStatefulWidget {
  const TimesheetMarkSheet({
    super.key,
    required this.person,
    required this.year,
    required this.month,
    this.day,
  });

  final TimesheetPerson person;
  final int year;
  final int month;

  /// The day to mark or to change: the range starts and ends on it, and the form with its mark.
  final TimesheetDay? day;

  static Future<void> show(
    BuildContext context, {
    required TimesheetPerson person,
    required int year,
    required int month,
    TimesheetDay? day,
  }) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) =>
        TimesheetMarkSheet(person: person, year: year, month: month, day: day),
  );

  @override
  ConsumerState<TimesheetMarkSheet> createState() => _TimesheetMarkSheetState();
}

class _TimesheetMarkSheetState extends ConsumerState<TimesheetMarkSheet>
    with SheetSubmit<TimesheetMarkSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _hours = TextEditingController(
    text: switch (widget.day) {
      final day? when widget.person.hasOwnHours(day) => formatHours(day.hours),
      _ => null,
    },
  );
  late final _comment = TextEditingController(text: widget.day?.comment);
  late DateTime _from = widget.day?.date ?? DateTime(widget.year, widget.month);
  late DateTime _to = _from;
  late _Mode _mode = _firstMode(widget.day);
  late TimesheetAbsenceReason? _reason = widget.day?.reason;

  /// A marked day opens with its mark. On a day off the only news is that the person worked, on a
  /// working day that they did not.
  static _Mode _firstMode(TimesheetDay? day) => switch (day) {
    null => _Mode.absent,
    _ when day.isException => day.isWorked ? _Mode.worked : _Mode.absent,
    _ => day.isPlanned ? _Mode.absent : _Mode.worked,
  };

  @override
  void dispose() {
    _hours.dispose();
    _comment.dispose();
    super.dispose();
  }

  List<DateTime> get _dates => TimesheetRules.range(_from, _to);

  bool get _rangeValid =>
      _dates.isNotEmpty && _dates.length <= TimesheetRules.maxDates;

  Future<void> _submit() async {
    if (!validateForm(_formKey) || !_rangeValid) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(timesheetActionsProvider);
    final dates = _dates;
    final form = TimesheetMarkForm(
      employeeUserId: widget.person.employeeUserId!,
      dates: dates,
      status: switch (_mode) {
        _Mode.absent => TimesheetDayStatus.absent,
        _Mode.worked => TimesheetDayStatus.worked,
        _Mode.clear => null,
      },
      reason: _reason,
      hours: TimesheetRules.parseHours(_hours.text),
      comment: _mode == _Mode.clear ? '' : _comment.text,
    );
    await submitAndClose(() async {
      await actions.markDays(form);
      messenger.showSuccess(l10n.timesheetMarkSaved(dates.length));
    });
  }

  void _edited(VoidCallback change) => setState(() {
    change();
    clearSubmitError();
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final error = submitError;
    final first = DateTime(widget.year, widget.month);
    final last = DateTime(widget.year, widget.month + 1, 0);
    const gap = SizedBox(height: AppSpacing.s3);
    return UnsavedSheetGuard(
      values: () => [_from, _to, _mode, _reason, _hours.text, _comment.text],
      isBusy: submitting,
      child: AppSheetFrame(
        title: l10n.timesheetMarkAction,
        subtitle: widget.person.fullName,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppDateRangeField(
                label: l10n.periodTitle,
                from: _from,
                to: _to,
                minDate: first,
                maxDate: last,
                enabled: enabled,
                errorText: _rangeValid
                    ? null
                    : l10n.timesheetMarkRangeInvalid(TimesheetRules.maxDates),
                onChanged: (from, to) => _edited(() {
                  _from = from;
                  _to = to ?? from;
                }),
              ),
              gap,
              AppChoiceChips<_Mode>(
                label: l10n.timesheetMarkStatus,
                options: [
                  AppSelectOption(
                    value: _Mode.absent,
                    label: l10n.timesheetMarkAbsent,
                  ),
                  AppSelectOption(
                    value: _Mode.worked,
                    label: l10n.timesheetMarkWorked,
                  ),
                  AppSelectOption(
                    value: _Mode.clear,
                    label: l10n.timesheetMarkClear,
                  ),
                ],
                value: _mode,
                enabled: enabled,
                onChanged: (mode) => _edited(() => _mode = mode),
              ),
              if (_mode == _Mode.absent) ...[
                gap,
                AppChoiceChips<TimesheetAbsenceReason>(
                  label: l10n.timesheetMarkReason,
                  options: [
                    for (final reason in TimesheetAbsenceReason.values)
                      AppSelectOption(value: reason, label: reason.label(l10n)),
                  ],
                  value: _reason,
                  enabled: enabled,
                  onChanged: (reason) => _edited(() => _reason = reason),
                ),
              ],
              if (_mode == _Mode.worked) ...[
                gap,
                AppTextField(
                  controller: _hours,
                  label: l10n.timesheetMarkHours,
                  hint: l10n.timesheetMarkHoursHint,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  enabled: enabled,
                  onChanged: (_) => clearSubmitError(),
                  validator: (value) =>
                      TimesheetRules.validWorkedHours(value ?? '')
                      ? null
                      : l10n.timesheetMarkHoursInvalid,
                ),
              ],
              if (_mode != _Mode.clear) ...[
                gap,
                AppTextField(
                  controller: _comment,
                  label: l10n.timesheetMarkComment,
                  hint: l10n.timesheetMarkCommentHint,
                  minLines: 2,
                  maxLines: 4,
                  enabled: enabled,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(TimesheetRules.commentMax),
                  ],
                  onChanged: (_) => clearSubmitError(),
                ),
              ],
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
                onPressed: submitting || !_rangeValid ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
