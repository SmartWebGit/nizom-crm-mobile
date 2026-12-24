import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/groups/domain/billing_start_subject.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_term_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_labeled_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';
import 'package:nizom_crm_mobile/shared/widgets/unsaved_sheet_guard.dart';

/// Saves the day payments count from; `months` only when the term was changed.
typedef BillingStartRequest = Future<void> Function(
  WidgetRef ref,
  DateTime date,
  int? months,
);

/// "Payment start date" of a course group or a cluster group (`group-activation.md` §8,
/// `clusters.md` §14.1): the day payment periods count from, when the branch began teaching before
/// it started the group here, and the term in months from that day. The term goes out only when it
/// was changed. For a group already started the change is immediate, so it asks first.
class BillingStartSheet extends ConsumerStatefulWidget {
  const BillingStartSheet({
    super.key,
    required this.subject,
    required this.save,
  });

  final BillingStartSubject subject;
  final BillingStartRequest save;

  static Future<void> show(
    BuildContext context, {
    required BillingStartSubject subject,
    required BillingStartRequest save,
  }) => showAppSheet<bool>(
    context,
    guarded: true,
    builder: (_) => BillingStartSheet(subject: subject, save: save),
  );

  @override
  ConsumerState<BillingStartSheet> createState() => _BillingStartSheetState();
}

class _BillingStartSheetState extends ConsumerState<BillingStartSheet>
    with SheetSubmit<BillingStartSheet> {
  late DateTime? _date =
      widget.subject.billingStartDate ?? widget.subject.startDate;
  late final int _initialMonths = widget.subject.durationMonth ?? 1;
  late int _months = _initialMonths;

  Future<void> _submit() async {
    final date = _date;
    if (date == null) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (widget.subject.started) {
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.groupBillingStartConfirmTitle,
        message: l10n.groupBillingStartConfirmMessage,
        confirmLabel: l10n.groupBillingStartConfirmSubmit,
        tone: AppTone.warning,
      );
      if (!confirmed || !mounted) return;
    }
    await submitAndClose(() async {
      await widget.save(ref, date, _months == _initialMonths ? null : _months);
      messenger.showSuccess(l10n.groupBillingStartSaved);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final enabled = !submitting && !isReadOnly;
    final error = submitError;
    const gap = SizedBox(height: AppSpacing.s3);

    return UnsavedSheetGuard(
      values: () => [_date, _months],
      isBusy: submitting,
      child: AppSheetFrame(
        title: l10n.groupBillingStartAction,
        subtitle: l10n.groupBillingStartSubtitle,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppDatePickerField(
              label: l10n.groupBillingStartDate,
              value: _date,
              minDate: widget.subject.earliest,
              maxDate: widget.subject.startDate,
              enabled: enabled,
              onChanged: (day) {
                _date = day;
                clearSubmitError();
              },
            ),
            const SizedBox(height: AppSpacing.s1h),
            // What happens to the journal differs: built from this day at the start, or only the
            // days ahead now.
            Text(
              widget.subject.started
                  ? l10n.groupBillingStartJournalActive
                  : l10n.groupBillingStartJournalNotStarted,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            gap,
            AppLabeledField(
              label: l10n.groupTermMonths,
              enabled: enabled,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppStepper(
                  value: _months,
                  min: 1,
                  max: GroupTermSheet.maxMonths,
                  onChanged: enabled
                      ? (months) {
                          _months = months;
                          clearSubmitError();
                        }
                      : null,
                ),
              ),
            ),
            if (error != null) ...[
              gap,
              AppErrorPlate(
                message: formReasonMessage(
                  l10n,
                  error,
                  fallback: l10n.groupBillingStartError,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: l10n.studentSaveSubmit,
              loading: submitting,
              locked: isReadOnly,
              onPressed: _date == null || submitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
