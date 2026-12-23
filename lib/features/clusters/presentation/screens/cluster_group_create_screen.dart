import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_form.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_draft.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/clusters_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_actions.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_pick_select.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_drafts_block.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_range_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/picked_image_field.dart';

/// "New cluster group" (the web's `/cluster-groups/create`): the name, the cluster, the term and a
/// description, then a subgroup per subject of the cluster with its mentor, classroom, time and
/// dates. All goes in one request; the group opens afterwards, still not launched.
class ClusterGroupCreateScreen extends ConsumerStatefulWidget {
  const ClusterGroupCreateScreen({super.key, this.clusterId});

  /// The cluster picked beforehand (from a cluster's card).
  final int? clusterId;

  @override
  ConsumerState<ClusterGroupCreateScreen> createState() =>
      _ClusterGroupCreateScreenState();
}

class _ClusterGroupCreateScreenState
    extends ConsumerState<ClusterGroupCreateScreen> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  late int? _clusterId = widget.clusterId;
  DateTime? _start;
  DateTime? _end;
  PickedFile? _image;

  /// `null` until the subgroups are touched: then one per subject of the cluster.
  List<SubgroupDraft>? _drafts;
  bool _tried = false;
  bool _busy = false;
  Object? _error;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _edit(VoidCallback change) => setState(() {
    change();
    _error = null;
  });

  List<SubgroupDraft> _seed(Cluster? cluster) => [
    for (final subject in cluster?.subjects ?? const <ClusterSubject>[])
      SubgroupDraft(
        subjectId: subject.subjectId,
        subjectName: subject.subjectName,
      ),
  ];

  Future<void> _submit(List<SubgroupDraft> drafts) async {
    if (_busy) return;
    setState(() => _tried = true);
    final clusterId = _clusterId;
    final valid =
        _name.text.trim().isNotEmpty &&
        clusterId != null &&
        CohortFormRules.validTerm(_start, _end) &&
        drafts.isNotEmpty &&
        drafts.every((draft) => draft.isComplete);
    if (!valid) return invalidFormFeedback();
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(cohortActionsProvider)
          .create(
            CohortForm(
              name: _name.text,
              description: _description.text,
              clusterId: clusterId,
              startDate: _start,
              endDate: _end,
              subgroups: drafts,
              image: _image,
            ),
          );
      messenger.showSuccess(l10n.clustersCohortCreated);
      if (router.canPop()) {
        router.pop();
      } else {
        router.go(AppRoutes.cohorts);
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = error);
        refusedFormFeedback();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !_busy && !isReadOnly;
    final clusterId = _clusterId;
    final cluster = clusterId == null
        ? null
        : ref.watch(clusterDetailProvider(clusterId)).value;
    final drafts = _drafts ?? _seed(cluster);
    final error = _error;
    const gap = SizedBox(height: AppSpacing.s3);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.clustersCohortCreateTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenH,
          AppSpacing.s2,
          AppSpacing.screenH,
          AppSpacing.s6,
        ),
        children: [
          if (isReadOnly) ...[
            AppErrorPlate(message: l10n.subscriptionReadOnlyBanner),
            gap,
          ],
          AppTextField(
            controller: _name,
            label: l10n.groupFormName,
            hint: l10n.clustersCohortNameHint,
            enabled: enabled,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              LengthLimitingTextInputFormatter(CohortFormRules.nameMax),
            ],
            autovalidateMode: _tried
                ? AutovalidateMode.always
                : AutovalidateMode.disabled,
            validator: (value) => (value ?? '').trim().isEmpty
                ? l10n.clustersCohortNameMissing
                : null,
            onChanged: (_) => _edit(() {}),
          ),
          gap,
          ClusterPickSelect(
            value: clusterId,
            enabled: enabled,
            errorText: _tried && clusterId == null
                ? l10n.clustersCohortClusterMissing
                : null,
            onChanged: (id) => _edit(() {
              _clusterId = id;
              _drafts = null;
            }),
          ),
          gap,
          AppDateRangeField(
            label: l10n.clustersCohortTerm,
            hint: l10n.clustersCohortStartHint,
            from: _start,
            to: _end,
            openEnd: true,
            enabled: enabled,
            errorText: CohortFormRules.validTerm(_start, _end)
                ? null
                : l10n.clustersCohortTermInvalid,
            onChanged: (start, end) => _edit(() {
              _start = start;
              _end = end;
            }),
            onCleared: () => _edit(() {
              _start = null;
              _end = null;
            }),
          ),
          gap,
          PickedImageField(
            label: l10n.courseImageLabel,
            emptyText: l10n.clustersImageNone,
            pickText: l10n.courseImagePick,
            removeText: l10n.courseImageRemove,
            value: _image,
            enabled: enabled,
            onChanged: (file) => _edit(() => _image = file),
          ),
          gap,
          AppTextField(
            controller: _description,
            label: l10n.groupFormDescription,
            hint: l10n.fieldOptional,
            enabled: enabled,
            maxLines: 3,
            inputFormatters: [
              LengthLimitingTextInputFormatter(CohortFormRules.descriptionMax),
            ],
          ),
          const SizedBox(height: AppSpacing.s5),
          SubgroupDraftsBlock(
            subjects: cluster?.subjects,
            drafts: drafts,
            termStart: _start,
            termEnd: _end,
            missing: _tried,
            enabled: enabled,
            onChanged: (list) => _edit(() => _drafts = list),
          ),
          if (error != null) ...[
            gap,
            AppErrorPlate(
              message: formReasonMessage(
                l10n,
                error,
                fallback: l10n.clustersCohortCreateError,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: l10n.clustersCohortCreateSubmit,
            loading: _busy,
            locked: isReadOnly,
            onPressed: _busy ? null : () => _submit(drafts),
          ),
        ],
      ),
    );
  }
}
