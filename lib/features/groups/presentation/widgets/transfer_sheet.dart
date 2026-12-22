import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/data/transfer_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_preview.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/transfer_confirmation.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/transfer_providers.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/transfer_decision_block.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/transfer_decision_draft.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/transfer_preview_section.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/transfer_target_select.dart';
import 'package:nizom_crm_mobile/shared/forms/form_feedback.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// "Move to another group" for course groups and cluster groups: picking the new group shows what
/// happens to each student's money, "Move" does exactly that. If anything changed in between, the
/// sums are read again and the person confirms once more.
class TransferSheet extends ConsumerStatefulWidget {
  const TransferSheet({
    super.key,
    required this.kind,
    required this.sourceId,
    required this.studentIds,
    required this.subtitle,
  });

  final TransferKind kind;

  /// The group the students leave.
  final int sourceId;
  final List<int> studentIds;

  /// Under the title: the student's name, or how many go.
  final String subtitle;

  /// `true` once moved.
  static Future<bool?> show(
    BuildContext context, {
    required TransferKind kind,
    required int sourceId,
    required List<int> studentIds,
    required String subtitle,
  }) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => TransferSheet(
      kind: kind,
      sourceId: sourceId,
      studentIds: studentIds,
      subtitle: subtitle,
    ),
  );

  @override
  ConsumerState<TransferSheet> createState() => _TransferSheetState();
}

class _TransferSheetState extends ConsumerState<TransferSheet>
    with SheetSubmit<TransferSheet> {
  int? _targetId;
  bool _tried = false;
  FirstPeriod? _picked;
  late final _decision = TransferDecisionDraft(
    onSettled: () {
      if (mounted) setState(() {});
    },
  );

  /// The last preview of the chosen group: kept on screen while a changed question is answered.
  TransferPreview? _last;

  final _confirmation = TransferConfirmation();

  @override
  void dispose() {
    _decision.dispose();
    super.dispose();
  }

  void _pickTarget(int? id) {
    _targetId = id;
    _picked = null;
    _last = null;
    _decision.clear();
    clearSubmitError();
  }

  Future<void> _submit(
    TransferRequest request,
    TransferPreview preview,
    String? reason,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    await submitAndClose(() async {
      final result = await _confirmation.send(
        ref,
        request,
        preview,
        reason: reason,
      );
      final done = l10n.transferDone(result.movedCount);
      if (result.shortCount > 0) {
        messenger.showWarning(
          '$done. ${l10n.transferDoneShort(result.shortCount)}',
        );
      } else {
        messenger.showSuccess(done);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final single = widget.studentIds.length == 1;
    final canDecide =
        single &&
        can(ref.watch(currentRoleProvider), AppAction.transferDecision);

    final target = _targetId;
    // Asked without the own sum first: the most that may be typed depends on the rest of the
    // question (the period, the lessons let go).
    final base = target == null
        ? null
        : (
            kind: widget.kind,
            sourceId: widget.sourceId,
            targetId: target,
            studentIds: widget.studentIds.join(','),
            firstPeriod: _picked,
            waive: canDecide && _decision.waive,
            amount: null,
          );
    final baseValue = base == null
        ? null
        : ref.watch(transferPreviewProvider(base));
    final counted = baseValue == null || baseValue.isLoading
        ? null
        : baseValue.value;
    final max = single
        ? (counted ?? _last)?.students.firstOrNull?.target?.manualLimit
        : null;
    final typed = canDecide ? _decision.settledAmount : null;
    final request =
        base != null &&
            counted != null &&
            typed != null &&
            !_decision.isTooLarge(max)
        ? withOwnSum(base, typed)
        : base;
    final value = request == null
        ? null
        : ref.watch(transferPreviewProvider(request));
    final fresh = value == null || value.isLoading || value.hasError
        ? null
        : value.value;
    if (fresh != null) _last = fresh;
    // The previous sums stay only while new ones are counted, never under a refusal.
    final shown = fresh ?? (value?.isLoading ?? false ? _last : null);
    final student = single ? _last?.students.firstOrNull : null;
    final needsReason = canDecide && _decision.needsReason;
    final ready =
        fresh != null &&
        fresh.movable.isNotEmpty &&
        (!canDecide ||
            (_decision.amountSettled && !_decision.isTooLarge(max))) &&
        (!needsReason || _decision.reasonValid);
    final count = shown?.movable.length ?? widget.studentIds.length;
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      values: () => _decision.values,
      isBusy: submitting,
      child: AppSheetFrame(
        title: widget.kind == TransferKind.group
            ? l10n.groupStudentTransfer
            : l10n.clustersTransferTitle,
        subtitle: widget.subtitle,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TransferTargetSelect(
              kind: widget.kind,
              sourceId: widget.sourceId,
              studentIds: widget.studentIds,
              value: target,
              missing: _tried && target == null,
              enabled: enabled,
              onChanged: _pickTarget,
            ),
            if (target == null) ...[
              const SizedBox(height: AppSpacing.s2),
              Text(
                l10n.transferPickTarget,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (request != null && value != null)
              TransferPreviewSection(
                value: value,
                shown: shown,
                single: single,
                picked: _picked,
                enabled: enabled,
                onPicked: (period) {
                  _picked = period;
                  clearSubmitError();
                },
                onRetry: () => ref.invalidate(transferPreviewProvider(request)),
              ),
            if (canDecide && target != null && student?.movable == true) ...[
              gap,
              TransferDecisionBlock(
                waive: _decision.waive,
                onWaive: (on) {
                  _decision.waive = on;
                  clearSubmitError();
                },
                amount: _decision.amount,
                onAmountChanged: () {
                  _decision.amountChanged();
                  clearSubmitError();
                },
                reason: _decision.reason,
                onReasonChanged: clearSubmitError,
                maxAmount: max,
                waivableAmount: student?.source?.waivableAmount ?? 0,
                amountTooLarge: _decision.isTooLarge(max),
                reasonRequired: needsReason,
                reasonValid: _decision.reasonValid,
                enabled: enabled,
              ),
            ],
            if (error != null) ...[
              gap,
              AppErrorPlate(
                message:
                    error is ApiException &&
                        error.code == TransferRepository.staleCode
                    ? l10n.transferStale
                    : formReasonMessage(
                        l10n,
                        error,
                        fallback: single
                            ? l10n.groupTransferError
                            : l10n.groupTransferErrorMany,
                      ),
              ),
            ],
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: count > 1
                  ? l10n.groupTransferMany(count)
                  : l10n.groupTransferSubmit,
              loading: submitting,
              locked: isReadOnly,
              onPressed: submitting || (target != null && !ready)
                  ? null
                  : () {
                      if (request == null || fresh == null) {
                        setState(() => _tried = true);
                        return invalidFormFeedback();
                      }
                      _submit(
                        request,
                        fresh,
                        needsReason ? _decision.trimmedReason : null,
                      );
                    },
            ),
          ],
        ),
      ),
    );
  }
}
