import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/amount_input.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_form.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_actions.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_subject_pills.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/required_chips_field.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/forms/validate_form.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/picked_image_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "New cluster" and "Edit cluster": the name, the status, the length in months, the monthly price,
/// on a new one the subjects of its menu (an edit changes the menu on the card), the description.
class ClusterFormSheet extends ConsumerStatefulWidget {
  const ClusterFormSheet({super.key, this.cluster});

  /// The cluster to edit; `null` for a new one.
  final Cluster? cluster;

  static Future<void> create(BuildContext context) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => const ClusterFormSheet(),
  );

  static Future<void> edit(BuildContext context, Cluster cluster) =>
      showAppSheet<bool>(
        context,
        guarded: true,
        builder: (_) => ClusterFormSheet(cluster: cluster),
      );

  @override
  ConsumerState<ClusterFormSheet> createState() => _ClusterFormSheetState();
}

class _ClusterFormSheetState extends ConsumerState<ClusterFormSheet>
    with SheetSubmit<ClusterFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.cluster?.name);
  late final _duration = TextEditingController(
    text: widget.cluster == null ? '' : '${widget.cluster!.durationInMonth}',
  );
  late final _price = TextEditingController(
    text: widget.cluster == null
        ? ''
        : formatAmountInput(widget.cluster!.price),
  );
  late final _description = TextEditingController(
    text: widget.cluster?.description,
  );

  // A new program is usually offered at once.
  late GroupStatus? _status = widget.cluster == null
      ? GroupStatus.active
      : widget.cluster!.status;
  final _subjects = <int>{};
  PickedFile? _image;
  bool _tried = false;

  @override
  void dispose() {
    _name.dispose();
    _duration.dispose();
    _price.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit(int? centerId) async {
    setState(() => _tried = true);
    final valid = validateForm(_formKey);
    final duration = ClusterFormRules.parseDuration(_duration.text);
    final price = ClusterFormRules.parsePrice(_price.text);
    final status = _status;
    if (!valid || duration == null || price == null || status == null) {
      return invalidFormFeedback();
    }
    final cluster = widget.cluster;
    final form = ClusterForm(
      name: _name.text,
      description: _description.text,
      durationInMonth: duration,
      price: price,
      status: status,
      subjectIds: cluster == null ? _subjects.toList() : null,
      image: _image,
    );
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(clusterActionsProvider);
    await submitAndClose(() async {
      if (cluster == null) {
        await actions.create(form, centerId: centerId);
        messenger.showSuccess(l10n.clustersCreated);
      } else {
        await actions.update(cluster.id, form, centerId: cluster.centerId);
        messenger.showSuccess(l10n.clustersSaved);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cluster = widget.cluster;
    final isNew = cluster == null;
    final centerId = ref.watch(effectiveCenterIdProvider);
    final noBranch = isNew && centerId == null;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly && !noBranch;
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      isBusy: submitting,
      values: () => [
        _name.text,
        _duration.text,
        _price.text,
        _description.text,
        _status,
        _image,
        (_subjects.toList()..sort()).join(','),
      ],
      child: AppSheetFrame(
        title: isNew ? l10n.clustersCreateTitle : l10n.clustersEditTitle,
        subtitle: cluster?.name,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (noBranch) ...[
                AppErrorPlate(message: l10n.clustersNoBranch),
                gap,
              ],
              AppTextField(
                controller: _name,
                label: l10n.groupFormName,
                hint: l10n.clustersFormNameHint,
                enabled: enabled,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(ClusterFormRules.nameMax),
                ],
                onChanged: (_) => clearSubmitError(),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? l10n.clustersFormNameMissing
                    : null,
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
              AppTextField(
                controller: _duration,
                label: l10n.clustersFormDuration,
                hint: '10',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                enabled: enabled,
                textInputAction: TextInputAction.next,
                onChanged: (_) => clearSubmitError(),
                validator: (value) =>
                    ClusterFormRules.parseDuration(value ?? '') == null
                    ? l10n.clustersFormDurationInvalid
                    : null,
              ),
              gap,
              AppTextField(
                controller: _price,
                label: l10n.clustersFormPrice,
                hint: '0',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: const [AmountInputFormatter()],
                enabled: enabled,
                textInputAction: TextInputAction.next,
                onChanged: (_) => clearSubmitError(),
                validator: (value) =>
                    ClusterFormRules.parsePrice(value ?? '') == null
                    ? l10n.clustersFormPriceInvalid
                    : null,
              ),
              if (isNew) ...[
                gap,
                ClusterSubjectPills(
                  picked: _subjects,
                  enabled: enabled,
                  onToggle: (id) {
                    if (!_subjects.remove(id)) _subjects.add(id);
                    clearSubmitError();
                  },
                ),
              ],
              gap,
              PickedImageField(
                label: l10n.courseImageLabel,
                emptyText: isNew
                    ? l10n.clustersImageNone
                    : l10n.clustersImageKeep,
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
                minLines: 2,
                maxLines: 4,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    ClusterFormRules.descriptionMax,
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
                    fallback: isNew
                        ? l10n.clustersCreateError
                        : l10n.clustersEditError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: isNew
                    ? l10n.clustersCreateSubmit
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
