import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_form.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_actions.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/required_chips_field.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_range_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/picked_image_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "Edit cluster group": the name, the status, the term and a description. The subgroups are
/// changed one by one from their rows.
class CohortEditSheet extends ConsumerStatefulWidget {
  const CohortEditSheet({super.key, required this.cohort});

  final ClusterGroup cohort;

  static Future<void> show(BuildContext context, ClusterGroup cohort) =>
      showAppSheet<bool>(
        context,
        guarded: true,
        builder: (_) => CohortEditSheet(cohort: cohort),
      );

  @override
  ConsumerState<CohortEditSheet> createState() => _CohortEditSheetState();
}

class _CohortEditSheetState extends ConsumerState<CohortEditSheet>
    with SheetSubmit<CohortEditSheet> {
  late final _name = TextEditingController(text: widget.cohort.name);
  late final _description = TextEditingController(
    text: widget.cohort.description ?? '',
  );
  late GroupStatus? _status = widget.cohort.status;
  late DateTime? _start = widget.cohort.startDate;
  late DateTime? _end = widget.cohort.endDate;
  PickedFile? _image;
  bool _tried = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _tried = true);
    final status = _status;
    if (_name.text.trim().isEmpty ||
        status == null ||
        !CohortFormRules.validTerm(_start, _end)) {
      return invalidFormFeedback();
    }
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(cohortActionsProvider);
    await submitAndClose(() async {
      await actions.update(
        widget.cohort.id,
        CohortEdit(
          name: _name.text,
          description: _description.text,
          status: status,
          startDate: _start,
          endDate: _end,
          image: _image,
        ),
      );
      messenger.showSuccess(l10n.clustersCohortSaved);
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
      isBusy: submitting,
      values: () => [
        _name.text,
        _description.text,
        _status,
        _start,
        _end,
        _image,
      ],
      child: AppSheetFrame(
        title: l10n.clustersCohortEditTitle,
        subtitle: widget.cohort.clusterName,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _name,
              label: l10n.groupFormName,
              enabled: enabled,
              hasError: _tried && _name.text.trim().isEmpty,
              inputFormatters: [
                LengthLimitingTextInputFormatter(CohortFormRules.nameMax),
              ],
              onChanged: (_) => clearSubmitError(),
            ),
            gap,
            RequiredChipsField<GroupStatus>(
              label: l10n.studentFormStatus,
              options: [
                for (final status in GroupStatus.values)
                  AppSelectOption(value: status, label: status.label(l10n)),
              ],
              value: _status,
              enabled: enabled,
              onChanged: (status) {
                _status = status;
                clearSubmitError();
              },
              missing: _tried && _status == null,
              missingText: l10n.studentFormStatusMissing,
            ),
            gap,
            AppDateRangeField(
              label: l10n.clustersCohortTerm,
              from: _start,
              to: _end,
              openEnd: true,
              enabled: enabled,
              errorText: CohortFormRules.validTerm(_start, _end)
                  ? null
                  : l10n.clustersCohortTermInvalid,
              onChanged: (start, end) {
                _start = start;
                _end = end;
                clearSubmitError();
              },
            ),
            gap,
            PickedImageField(
              label: l10n.courseImageLabel,
              emptyText: l10n.clustersImageKeep,
              pickText: l10n.courseImagePick,
              removeText: l10n.courseImageRemove,
              value: _image,
              enabled: enabled,
              onChanged: (file) {
                setState(() => _image = file);
                clearSubmitError();
              },
            ),
            gap,
            AppTextField(
              controller: _description,
              label: l10n.groupFormDescription,
              hint: l10n.fieldOptional,
              enabled: enabled,
              maxLines: 3,
              inputFormatters: [
                LengthLimitingTextInputFormatter(
                  CohortFormRules.descriptionMax,
                ),
              ],
              onChanged: (_) => clearSubmitError(),
            ),
            if (error != null) ...[
              gap,
              AppErrorPlate(
                message: formReasonMessage(
                  l10n,
                  error,
                  fallback: l10n.clustersCohortEditError,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: l10n.studentSaveSubmit,
              loading: submitting,
              locked: isReadOnly,
              onPressed: submitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
