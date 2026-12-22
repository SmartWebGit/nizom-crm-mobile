import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/data/group_extras_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/mentor_assignment.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_member_actions.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_options_provider.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';
import 'package:nizom_crm_mobile/shared/widgets/toast_event.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// "Extra mentors": teachers besides the main one who see the group and its journal as their own.
/// A pick adds one at once (a teacher needs a salary contract for today); "×" takes one off, and
/// their future lessons go to the others. The sheet stays open for the next change.
class GroupMentorsSheet extends ConsumerStatefulWidget {
  const GroupMentorsSheet({super.key, required this.group});

  final Group group;

  static Future<void> show(BuildContext context, Group group) =>
      showAppSheet<void>(
        context,
        builder: (_) => GroupMentorsSheet(group: group),
      );

  @override
  ConsumerState<GroupMentorsSheet> createState() => _GroupMentorsSheetState();
}

class _GroupMentorsSheetState extends ConsumerState<GroupMentorsSheet> {
  bool _busy = false;
  Object? _error;

  Future<void> _run(
    Future<void> Function() change,
    String done, {
    ToastEvent event = ToastEvent.saved,
  }) async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await change();
      messenger.showSuccess(done, event: event);
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = error);
        refusedFormFeedback();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add(int mentorId) {
    final actions = ref.read(groupMemberActionsProvider);
    return _run(
      () => actions.addMentors(widget.group.id, [mentorId]),
      context.l10n.groupMentorAdded,
    );
  }

  Future<void> _remove(MentorAssignment mentor) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.groupMentorRemoveConfirm,
      message: l10n.groupMentorRemoveMessage(mentor.mentorName),
      confirmLabel: l10n.groupMentorRemove,
      danger: true,
    );
    if (!confirmed || !mounted) return;
    final actions = ref.read(groupMemberActionsProvider);
    await _run(
      () => actions.removeMentor(widget.group.id, mentor.id),
      l10n.groupMentorRemoved,
      event: ToastEvent.removed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final groupId = widget.group.id;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !_busy && !isReadOnly;
    final mentors = ref.watch(groupMentorsProvider(groupId));
    final options = ref.watch(activeMentorOptionsProvider).value ?? const [];
    final taken = {
      widget.group.mentor.id,
      for (final mentor in mentors.value ?? const <MentorAssignment>[])
        mentor.mentorId,
    };
    final error = _error;

    return AppSheetFrame(
      title: l10n.groupMentorsAction,
      subtitle: l10n.groupMentorsSubtitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          mentors.when(
            skipLoadingOnReload: true,
            loading: () => const SkeletonBox(height: 56),
            error: (e, _) => BlockErrorCard(
              message: errorMessage(l10n, e),
              onRetry: () => ref.invalidate(groupMentorsProvider(groupId)),
            ),
            data: (list) => list.isEmpty
                ? EmptyState(
                    message: l10n.groupMentorsEmpty,
                    icon: LucideIcons.users,
                    framed: false,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (index, mentor) in list.indexed) ...[
                        if (index > 0) const SizedBox(height: AppSpacing.s1h),
                        AppTile(
                          title: mentor.mentorName,
                          subtitle: mentor.isActive
                              ? null
                              : l10n.groupMentorPaused,
                          leading: UserAvatar(
                            name: mentor.mentorName,
                            id: mentor.mentorId,
                          ),
                          showChevron: false,
                          trailing: AppIconButton(
                            icon: LucideIcons.x,
                            variant: AppIconButtonVariant.secondary,
                            tooltip: l10n.groupMentorRemove,
                            onPressed: enabled ? () => _remove(mentor) : null,
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: AppSpacing.s3),
          AppSelect<int>(
            label: l10n.groupMentorsAdd,
            hint: l10n.groupFormPick,
            labelAbove: true,
            enabled: enabled && mentors.hasValue,
            options: [
              for (final option in options)
                if (!taken.contains(option.id))
                  AppSelectOption(value: option.id, label: option.fullName),
            ],
            value: null,
            onChanged: (id) {
              if (id != null) _add(id);
            },
          ),
          if (error != null) ...[
            const SizedBox(height: AppSpacing.s3),
            AppErrorPlate(
              message:
                  error is ApiException &&
                      error.code == GroupExtrasRepository.mentorNoContractCode
                  ? l10n.groupFormMentorNoContract
                  : formReasonMessage(
                      l10n,
                      error,
                      fallback: l10n.groupMentorError,
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
