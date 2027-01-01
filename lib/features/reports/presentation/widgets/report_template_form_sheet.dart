import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_period_preset.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_template.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/report_period_preset_text.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_switch.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "Save as a template" and "Edit template" (web `SaveTemplateForm`): a name, the period counted
/// anew each time, and whether the branch sees it (Manager). A new template takes the filters,
/// columns and order on screen; a changed one keeps its own until the switch says to take them from
/// the screen, so a new name does not wipe what it remembers.
class ReportTemplateFormSheet extends ConsumerStatefulWidget {
  const ReportTemplateFormSheet({
    super.key,
    required this.report,
    required this.current,
    this.template,
  });

  final ReportDef report;

  /// What the report on screen is asked for.
  final ReportQuery current;

  /// The template to change; `null` for a new one.
  final ReportTemplate? template;

  static Future<void> show(
    BuildContext context, {
    required ReportDef report,
    required ReportQuery current,
    ReportTemplate? template,
  }) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => ReportTemplateFormSheet(
      report: report,
      current: current,
      template: template,
    ),
  );

  @override
  ConsumerState<ReportTemplateFormSheet> createState() =>
      _ReportTemplateFormSheetState();
}

class _ReportTemplateFormSheetState
    extends ConsumerState<ReportTemplateFormSheet>
    with SheetSubmit<ReportTemplateFormSheet> {
  /// The longest name the server takes.
  static const _nameMax = 100;

  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.template?.name);
  late final List<ReportPeriodPreset> _presets = ReportPeriodPreset.forTemplate(
    widget.report.period.type,
  );
  late ReportPeriodPreset? _preset = switch (widget.template) {
    final template? => template.periodPreset,
    null when _presets.isNotEmpty => ReportPeriodPreset.thisMonth,
    null => null,
  };
  late bool _isShared = widget.template?.isShared ?? false;
  late bool _fromScreen = widget.template == null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!validateForm(_formKey)) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(reportsActionsProvider);
    final template = widget.template;
    await submitAndClose(() async {
      await actions.saveTemplate(
        widget.report.key,
        ReportTemplateDraft(
          name: _name.text,
          isShared: _isShared,
          periodPreset: _preset,
          settings: _fromScreen || template == null
              ? widget.current
              : template.settings,
        ),
        id: template?.id,
      );
      messenger.showSuccess(l10n.reportsTemplateSaved);
    });
  }

  Widget _switch({
    required String title,
    required String hint,
    required bool value,
    required bool enabled,
    required ValueChanged<bool> onChanged,
  }) {
    void change(bool next) {
      onChanged(next);
      clearSubmitError();
    }

    return AppTile(
      title: title,
      subtitle: hint,
      showChevron: false,
      trailing: AppSwitch(value: value, onChanged: enabled ? change : null),
      onTap: enabled ? () => change(!value) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isNew = widget.template == null;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => [_name.text, _preset, _isShared, _fromScreen],
      child: AppSheetFrame(
        title: isNew ? l10n.reportsTemplateNew : l10n.reportsTemplateEdit,
        subtitle: isNew ? l10n.reportsTemplateNewHint : widget.template?.name,
        footer: AppButton(
          label: l10n.studentSaveSubmit,
          loading: submitting,
          locked: isReadOnly,
          onPressed: submitting ? null : _submit,
        ),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _name,
                label: l10n.reportsTemplateName,
                hint: l10n.reportsTemplateNameHint,
                enabled: enabled,
                textInputAction: TextInputAction.done,
                inputFormatters: [LengthLimitingTextInputFormatter(_nameMax)],
                onChanged: (_) => clearSubmitError(),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? l10n.reportsTemplateNameRequired
                    : null,
              ),
              if (_presets.isNotEmpty) ...[
                gap,
                AppChoiceChips<ReportPeriodPreset?>(
                  label: l10n.periodTitle,
                  options: [
                    for (final preset in _presets)
                      AppSelectOption(value: preset, label: preset.label(l10n)),
                  ],
                  value: _preset,
                  enabled: enabled,
                  onChanged: (preset) {
                    setState(() => _preset = preset);
                    clearSubmitError();
                  },
                ),
              ],
              if (can(
                ref.watch(currentRoleProvider),
                AppAction.reportTemplatesShare,
              )) ...[
                gap,
                _switch(
                  title: l10n.reportsTemplateShare,
                  hint: l10n.reportsTemplateShareHint,
                  value: _isShared,
                  enabled: enabled,
                  onChanged: (value) => setState(() => _isShared = value),
                ),
              ],
              if (!isNew) ...[
                gap,
                _switch(
                  title: l10n.reportsTemplateFromScreen,
                  hint: l10n.reportsTemplateFromScreenHint,
                  value: _fromScreen,
                  enabled: enabled,
                  onChanged: (value) => setState(() => _fromScreen = value),
                ),
              ],
              if (error != null) ...[
                gap,
                AppErrorPlate(
                  message: formReasonMessage(
                    l10n,
                    error,
                    fallback: l10n.reportsTemplateSaveFailed,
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
