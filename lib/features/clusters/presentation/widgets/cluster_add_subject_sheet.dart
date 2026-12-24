import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_form.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/named_item.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_actions.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/clusters_providers.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "Add subject" to a cluster's menu: one of the catalog that is not in the menu yet, or a new
/// subject by name (it joins the catalog too).
class ClusterAddSubjectSheet extends ConsumerStatefulWidget {
  const ClusterAddSubjectSheet({super.key, required this.cluster});

  final Cluster cluster;

  static Future<void> show(BuildContext context, Cluster cluster) =>
      showAppSheet<bool>(
        context,
        guarded: true,
        builder: (_) => ClusterAddSubjectSheet(cluster: cluster),
      );

  @override
  ConsumerState<ClusterAddSubjectSheet> createState() =>
      _ClusterAddSubjectSheetState();
}

class _ClusterAddSubjectSheetState extends ConsumerState<ClusterAddSubjectSheet>
    with SheetSubmit<ClusterAddSubjectSheet> {
  final _name = TextEditingController();
  bool _fromCatalog = true;
  int? _subjectId;
  bool _tried = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _missing =>
      _fromCatalog ? _subjectId == null : _name.text.trim().isEmpty;

  Future<void> _submit() async {
    setState(() => _tried = true);
    if (_missing) return invalidFormFeedback();
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(clusterActionsProvider);
    await submitAndClose(() async {
      await actions.addSubject(
        widget.cluster.id,
        subjectId: _fromCatalog ? _subjectId : null,
        subjectName: _fromCatalog ? null : _name.text,
      );
      messenger.showSuccess(l10n.clustersSubjectAdded);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final error = submitError;
    final inMenu = {
      for (final subject in widget.cluster.subjects) subject.subjectId,
    };
    final catalog =
        ref.watch(subjectOptionsProvider).value ?? const <NamedItem>[];
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      values: () => [_fromCatalog, _subjectId, _name.text],
      isBusy: submitting,
      child: AppSheetFrame(
        title: l10n.clustersSubjectAdd,
        subtitle: widget.cluster.name,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSegmented<bool>(
              segments: [
                AppSegment(value: true, label: l10n.clustersSubjectFromCatalog),
                AppSegment(value: false, label: l10n.clustersSubjectNew),
              ],
              selected: _fromCatalog,
              onChanged: (value) => setState(() {
                _fromCatalog = value;
                _tried = false;
              }),
            ),
            gap,
            if (_fromCatalog)
              AppSelect<int>(
                label: l10n.clustersSubjectPick,
                labelAbove: true,
                hint: l10n.groupFormPick,
                enabled: enabled,
                options: [
                  for (final subject in catalog)
                    if (!inMenu.contains(subject.id))
                      AppSelectOption(value: subject.id, label: subject.name),
                ],
                value: _subjectId,
                onChanged: (id) {
                  _subjectId = id;
                  clearSubmitError();
                },
              )
            else
              AppTextField(
                controller: _name,
                label: l10n.clustersSubjectPick,
                hint: l10n.clustersSubjectNewHint,
                enabled: enabled,
                hasError: _tried && _missing,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(ClusterFormRules.nameMax),
                ],
                onChanged: (_) => clearSubmitError(),
              ),
            if (_tried && _missing) ...[
              const SizedBox(height: AppSpacing.s1),
              Text(
                l10n.clustersSubjectMissing,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            if (error != null) ...[
              gap,
              AppErrorPlate(
                message: formReasonMessage(
                  l10n,
                  error,
                  fallback: l10n.clustersSubjectAddError,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: l10n.clustersSubjectAdd,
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
