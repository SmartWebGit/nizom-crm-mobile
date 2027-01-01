import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_subgroup.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cohort_form.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_actions.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_mentor_team.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_classroom_select.dart';
import 'package:nizom_crm_mobile/shared/files/app_file_picker.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/picked_image_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/send_with_mentor_conflict.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "Edit subgroup": the name, the classroom and the mentor team (the first is the main one). The
/// lesson dates have their own sheet. A mentor busy elsewhere at that time is asked about.
class SubgroupEditSheet extends ConsumerStatefulWidget {
  const SubgroupEditSheet({
    super.key,
    required this.cohortId,
    required this.subgroup,
  });

  final int cohortId;
  final ClusterSubgroup subgroup;

  static Future<void> show(
    BuildContext context, {
    required int cohortId,
    required ClusterSubgroup subgroup,
  }) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => SubgroupEditSheet(cohortId: cohortId, subgroup: subgroup),
  );

  @override
  ConsumerState<SubgroupEditSheet> createState() => _SubgroupEditSheetState();
}

class _SubgroupEditSheetState extends ConsumerState<SubgroupEditSheet> {
  late final _name = TextEditingController(text: widget.subgroup.name);
  late int? _classroomId = widget.subgroup.classroomId;
  late List<GroupMentor> _team = [...widget.subgroup.mentors];
  PickedFile? _image;
  bool _tried = false;
  bool _busy = false;
  Object? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _edit(VoidCallback change) => setState(() {
    change();
    _error = null;
  });

  bool get _teamChanged {
    final before = [for (final mentor in widget.subgroup.mentors) mentor.id];
    final after = [for (final mentor in _team) mentor.id];
    return before.length != after.length ||
        before.indexed.any((entry) => after[entry.$1] != entry.$2);
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _tried = true);
    if (_name.text.trim().isEmpty || _team.isEmpty) {
      return invalidFormFeedback();
    }
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final actions = ref.read(cohortActionsProvider);
    final edit = SubgroupEdit(
      name: _name.text,
      mainMentorId: _team.first.id,
      classroomId: _classroomId,
      description: widget.subgroup.description ?? '',
      image: _image,
    );
    final mentorIds = _teamChanged
        ? [for (final mentor in _team) mentor.id]
        : null;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final saved = await sendWithMentorConflictCheck<bool>(context, ({
        required bool confirmMentorConflict,
      }) async {
        await actions.updateSubgroup(
          widget.cohortId,
          widget.subgroup.groupId,
          edit: edit,
          mentorIds: mentorIds,
          confirmMentorConflict: confirmMentorConflict,
        );
        return true;
      });
      if (saved != true) return;
      messenger.showSuccess(l10n.clustersSubgroupSaved);
      if (mounted) navigator.pop(true);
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
    final error = _error;
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      values: () => [
        _name.text,
        _classroomId,
        _image,
        for (final mentor in _team) mentor.id,
      ],
      isBusy: _busy,
      child: AppSheetFrame(
        title: l10n.clustersSubgroupEditTitle,
        subtitle: widget.subgroup.subject,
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
              onChanged: (_) => _edit(() {}),
            ),
            gap,
            GroupClassroomSelect(
              value: _classroomId,
              enabled: enabled,
              onChanged: (id) => _edit(() => _classroomId = id),
            ),
            gap,
            PickedImageField(
              label: l10n.courseImageLabel,
              emptyText: l10n.clustersImageKeep,
              pickText: l10n.courseImagePick,
              removeText: l10n.courseImageRemove,
              value: _image,
              enabled: enabled,
              onChanged: (file) => _edit(() => _image = file),
            ),
            const SizedBox(height: AppSpacing.s4),
            SubgroupMentorTeam(
              team: _team,
              missing: _tried,
              enabled: enabled,
              onChanged: (team) => _edit(() => _team = team),
            ),
            if (error != null) ...[
              gap,
              AppErrorPlate(
                message: formReasonMessage(
                  l10n,
                  error,
                  fallback: l10n.clustersSubgroupEditError,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: l10n.studentSaveSubmit,
              loading: _busy,
              locked: isReadOnly,
              onPressed: _busy ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
