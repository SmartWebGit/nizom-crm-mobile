import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/groups/data/join_preview_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_preview.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_member_actions.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_pickers_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/join_preview_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/join_preview_block.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// "Add students": the branch's students by name or phone, several at once. Those already in the
/// group are greyed. A started group takes the first period from each wallet on the server.
class GroupAddStudentsSheet extends ConsumerStatefulWidget {
  const GroupAddStudentsSheet({super.key, required this.group});

  final Group group;

  static Future<void> show(BuildContext context, Group group) =>
      showAppSheet<bool>(
        context,
        guarded: true,
        builder: (_) => GroupAddStudentsSheet(group: group),
      );

  @override
  ConsumerState<GroupAddStudentsSheet> createState() =>
      _GroupAddStudentsSheetState();
}

class _GroupAddStudentsSheetState extends ConsumerState<GroupAddStudentsSheet>
    with SheetSubmit<GroupAddStudentsSheet> {
  String _search = '';

  /// Picked students by id, kept while the search changes.
  final _picked = <int, String>{};

  FirstPeriod? _firstPeriod;

  /// What is asked about: one picked student has their own discount, several see the course price.
  JoinTarget get _join => (
    kind: TransferKind.group,
    targetId: widget.group.id,
    studentId: _picked.length == 1 ? _picked.keys.first : null,
  );

  /// Picks or drops [student]; [clearSubmitError] rebuilds the sheet.
  void _toggle(StudentListItem student) {
    if (!_picked.containsKey(student.id)) {
      _picked[student.id] = student.fullName;
    } else {
      _picked.remove(student.id);
    }
    // Other students, other sums: the choice is asked again.
    _firstPeriod = null;
    clearSubmitError();
  }

  Future<void> _submit(FirstPeriod? firstPeriod) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(groupMemberActionsProvider);
    final join = _join;
    await submitAndClose(() async {
      try {
        await actions.addStudents(
          widget.group.id,
          _picked.keys.toList(),
          firstPeriod: firstPeriod,
        );
      } on ApiException catch (error) {
        // It became the activation day since the preview: read it again, it asks for the choice.
        if (error.code == firstPeriodRequiredCode) {
          ref.invalidate(joinPreviewProvider(join));
        }
        rethrow;
      }
      messenger.showSuccess(l10n.groupStudentsAdded);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = submitError;
    final inGroup = {
      for (final student
          in ref.watch(groupStudentsProvider(widget.group.id)).value ??
              const <GroupStudent>[])
        student.studentId,
    };
    final results = ref.watch(studentPickProvider(_search.trim()));
    const gap = SizedBox(height: AppSpacing.s3);
    final preview = _picked.isEmpty
        ? null
        : ref.watch(joinPreviewProvider(_join));
    final data = preview?.value;
    final waiting =
        (preview?.isLoading ?? false) ||
        (data?.choiceRequired == true && _firstPeriod == null);

    return UnsavedSheetGuard(
      values: () => [...(_picked.keys.toList()..sort()), _firstPeriod],
      isBusy: submitting,
      child: AppSheetFrame(
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSheetHeader(
              title: l10n.groupAddStudents,
              subtitle: widget.group.name,
            ),
            const SizedBox(height: AppSpacing.s2),
            SearchField(
              hint: l10n.groupAddStudentsSearch,
              onChanged: (text) => setState(() => _search = text),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            results.when(
              skipLoadingOnReload: true,
              loading: () => const Column(
                children: [
                  SkeletonBox(height: 56),
                  SizedBox(height: AppSpacing.s1h),
                  SkeletonBox(height: 56),
                ],
              ),
              error: (e, _) => BlockErrorCard(
                message: errorMessage(l10n, e),
                onRetry: () =>
                    ref.invalidate(studentPickProvider(_search.trim())),
              ),
              data: (page) => page.data.isEmpty
                  ? EmptyState(
                      message: l10n.optionsNothingFound,
                      icon: LucideIcons.searchX,
                      framed: false,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (index, student) in page.data.indexed) ...[
                          if (index > 0) const SizedBox(height: AppSpacing.s1h),
                          _row(context, student, inGroup.contains(student.id)),
                        ],
                      ],
                    ),
            ),
            if (_picked.isNotEmpty) ...[
              gap,
              JoinPreviewBlock(
                target: _join,
                picked: _firstPeriod,
                enabled: !submitting,
                onChanged: (period) {
                  _firstPeriod = period;
                  clearSubmitError();
                },
              ),
            ],
            if (error != null) ...[
              gap,
              AppErrorPlate(
                message: formReasonMessage(
                  l10n,
                  error,
                  fallback: l10n.groupAddStudentsError,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: l10n.groupAddStudentsSubmit(_picked.length),
              loading: submitting,
              locked: isReadOnly,
              onPressed: _picked.isEmpty || submitting || waiting
                  ? null
                  : () => _submit(data?.toSend(_firstPeriod)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, StudentListItem student, bool inGroup) {
    final picked = _picked.containsKey(student.id);
    final groups = student.groups.map((group) => group.name).join(', ');
    return AppTile(
      title: student.fullName,
      subtitle: inGroup
          ? context.l10n.groupAddStudentsInGroup
          : (groups.isEmpty ? null : groups),
      leading: UserAvatar(
        name: student.fullName,
        imageUrl: student.imageUrl,
        id: student.id,
      ),
      trailing: picked ? const Icon(LucideIcons.check) : null,
      state: picked ? TileState.selected : TileState.normal,
      showChevron: false,
      onTap: inGroup || submitting ? null : () => _toggle(student),
    );
  }
}
