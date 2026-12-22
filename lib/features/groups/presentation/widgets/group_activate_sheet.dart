import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/data/group_activation_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/activation_preview.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/activation_preview_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_actions.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_first_period_choice.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// "Start the group": how many students pay now and, when payments count from an earlier day, how
/// they pay for the first period (`group-activation.md` §8.1). A billing start the server would
/// refuse is said before the button.
class GroupActivateSheet extends ConsumerStatefulWidget {
  const GroupActivateSheet({
    super.key,
    required this.groupId,
    required this.title,
    this.onActivated,
  });

  final int groupId;

  /// The group's name under the sheet's title.
  final String title;

  /// Called after the group started, to reload the screen it was started from (a cluster's
  /// subgroup lives in its cohort's data).
  final VoidCallback? onActivated;

  static Future<void> show(BuildContext context, Group group) =>
      showAppSheet<bool>(
        context,
        builder: (_) =>
            GroupActivateSheet(groupId: group.id, title: group.name),
      );

  /// The same sheet for a subgroup of a cluster group, which is a group of its own.
  static Future<void> showSubgroup(
    BuildContext context, {
    required int groupId,
    required String title,
    required VoidCallback onActivated,
  }) => showAppSheet<bool>(
    context,
    builder: (_) => GroupActivateSheet(
      groupId: groupId,
      title: title,
      onActivated: onActivated,
    ),
  );

  @override
  ConsumerState<GroupActivateSheet> createState() => _GroupActivateSheetState();
}

class _GroupActivateSheetState extends ConsumerState<GroupActivateSheet>
    with SheetSubmit<GroupActivateSheet> {
  FirstPeriod? _firstPeriod;

  /// The button was pressed without an answer to the question.
  bool _tried = false;

  Future<void> _submit(ActivationPreview preview) async {
    if (preview.choiceRequired && _firstPeriod == null) {
      setState(() => _tried = true);
      return invalidFormFeedback();
    }
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final groupId = widget.groupId;
    await submitAndClose(() async {
      try {
        final charged = await ref
            .read(groupActionsProvider)
            .activate(groupId, firstPeriod: _firstPeriod);
        widget.onActivated?.call();
        if (charged) {
          messenger.showSuccess(l10n.groupActivated);
        } else {
          messenger.showWarning(l10n.groupActivatedChargeLater);
        }
      } on ApiException catch (error) {
        // The billing start moved while the sheet was open: ask again with fresh amounts.
        if (error.code == GroupActivationRepository.firstPeriodRequiredCode) {
          setState(() => _firstPeriod = null);
          ref.invalidate(activationPreviewProvider(groupId));
        }
        rethrow;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final groupId = widget.groupId;
    final preview = ref.watch(activationPreviewProvider(groupId));
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return AppSheetFrame(
      title: l10n.groupActivateTitle,
      subtitle: widget.title,
      child: preview.when(
        loading: () => const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [SkeletonBox(height: 44), gap, SkeletonBox(height: 54)],
        ),
        error: (e, _) => BlockErrorCard(
          message: errorMessage(l10n, e),
          onRetry: () => ref.invalidate(activationPreviewProvider(groupId)),
        ),
        data: (data) {
          final refused = data.activationError;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.groupActivateMessage(data.studentCount),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (refused != null) ...[gap, AppErrorPlate(message: refused)],
              if (data.choiceRequired) ...[
                gap,
                GroupFirstPeriodChoice(
                  preview: data,
                  value: _firstPeriod,
                  enabled: !submitting,
                  onChanged: (period) {
                    _firstPeriod = period;
                    clearSubmitError();
                  },
                ),
                if (_tried && _firstPeriod == null) ...[
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    l10n.groupFirstPeriodMissing,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: Theme.of(context).colorScheme.error),
                  ),
                ],
              ],
              if (error != null) ...[
                gap,
                AppErrorPlate(
                  message: formReasonMessage(
                    l10n,
                    error,
                    fallback: l10n.groupActivateError,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: l10n.groupActivateSubmit,
                loading: submitting,
                locked: isReadOnly,
                onPressed: refused != null || submitting
                    ? null
                    : () => _submit(data),
              ),
            ],
          );
        },
      ),
    );
  }
}
