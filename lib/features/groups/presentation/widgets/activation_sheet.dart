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
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_first_period_choice.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// Sends the start with the answer to "how is the first period paid" and tells how it went.
typedef ActivationRequest = Future<void> Function(
  WidgetRef ref,
  ScaffoldMessengerState messenger,
  FirstPeriod? firstPeriod,
);

/// The start of a course group, a cluster's subgroup or a whole cluster group: what will happen
/// and, when payments count from an earlier day, how the students pay for the first period
/// (`nizom-docs/api/group-activation.md` §8.1, `clusters.md` §14.2). A billing start the server
/// would refuse is said before the button, with a way to correct it.
///
/// Opened through `GroupActivateSheet` and `CohortActivateSheet`, which know what is started. While
/// the start is on its way the sheet stays: closed, it would take the server's answer with it.
/// Open it with `showAppSheet(guarded: true)`.
class ActivationSheet extends ConsumerStatefulWidget {
  const ActivationSheet({
    super.key,
    required this.name,
    required this.preview,
    required this.message,
    required this.activate,
    this.onEditBillingStart,
  });

  /// What is started, under the sheet's title.
  final String name;

  /// What the server asks before the start; read afresh each time the sheet opens.
  final FutureProvider<ActivationPreview> preview;

  /// What the start does, in one or two sentences.
  final String Function(ActivationPreview preview) message;
  final ActivationRequest activate;

  /// Opens the billing start form when its date is refused; `null`: the person may not change it.
  final VoidCallback? onEditBillingStart;

  @override
  ConsumerState<ActivationSheet> createState() => _ActivationSheetState();
}

class _ActivationSheetState extends ConsumerState<ActivationSheet>
    with SheetSubmit<ActivationSheet> {
  FirstPeriod? _firstPeriod;

  /// The button was pressed without an answer to the question.
  bool _tried = false;

  Future<void> _submit(ActivationPreview preview) async {
    if (preview.choiceRequired && _firstPeriod == null) {
      setState(() => _tried = true);
      return invalidFormFeedback();
    }
    final messenger = ScaffoldMessenger.of(context);
    await submitAndClose(() async {
      try {
        await widget.activate(ref, messenger, _firstPeriod);
      } on ApiException catch (error) {
        // The billing start moved while the sheet was open: ask again with fresh amounts.
        if (error.code == GroupActivationRepository.firstPeriodRequiredCode) {
          if (mounted) setState(() => _firstPeriod = null);
          ref.invalidate(widget.preview);
        }
        rethrow;
      }
    });
  }

  void _editBillingStart() {
    Navigator.of(context).pop();
    widget.onEditBillingStart?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      values: () => const [],
      isBusy: submitting,
      child: AppSheetFrame(
        title: l10n.groupActivateTitle,
        subtitle: widget.name,
        child: ref
            .watch(widget.preview)
            .when(
              loading: () => const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SkeletonBox(height: 44),
                  gap,
                  SkeletonBox(height: 54),
                ],
              ),
              error: (error, _) => BlockErrorCard(
                message: errorMessage(l10n, error),
                onRetry: () => ref.invalidate(widget.preview),
              ),
              data: (preview) {
                final refused = preview.activationError;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.message(preview),
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (refused != null) ...[
                      gap,
                      AppErrorPlate(message: refused),
                      gap,
                      Text(
                        l10n.groupActivateFixBillingStart,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ] else if (preview.choiceRequired) ...[
                      gap,
                      GroupFirstPeriodChoice(
                        preview: preview,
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
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.error,
                          ),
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
                    if (refused != null && widget.onEditBillingStart != null)
                      AppButton(
                        label: l10n.groupBillingStartAction,
                        locked: isReadOnly,
                        onPressed: _editBillingStart,
                      )
                    else
                      AppButton(
                        label: l10n.groupActivateSubmit,
                        loading: submitting,
                        locked: isReadOnly,
                        onPressed: refused != null || submitting
                            ? null
                            : () => _submit(preview),
                      ),
                  ],
                );
              },
            ),
      ),
    );
  }
}
