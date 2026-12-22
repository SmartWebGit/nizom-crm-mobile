import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/data/join_preview_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/join_preview_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/join_preview_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/sheet_submit.dart';

/// "Return the student" to a course group or a cluster group they left: returning charges the rest
/// of the current period, so the sum is shown first and "in full / for the lessons left" is asked.
class RestoreStudentSheet extends ConsumerStatefulWidget {
  const RestoreStudentSheet({
    super.key,
    required this.target,
    required this.studentName,
    required this.send,
    required this.success,
    required this.errorFallback,
  });

  /// The group returned to, and who returns.
  final JoinTarget target;
  final String studentName;
  final Future<void> Function(FirstPeriod? firstPeriod) send;
  final String success;
  final String errorFallback;

  static Future<void> show(
    BuildContext context, {
    required JoinTarget target,
    required String studentName,
    required Future<void> Function(FirstPeriod? firstPeriod) send,
    required String success,
    required String errorFallback,
  }) => showAppSheet<bool>(
    context,
    builder: (_) => RestoreStudentSheet(
      target: target,
      studentName: studentName,
      send: send,
      success: success,
      errorFallback: errorFallback,
    ),
  );

  @override
  ConsumerState<RestoreStudentSheet> createState() =>
      _RestoreStudentSheetState();
}

class _RestoreStudentSheetState extends ConsumerState<RestoreStudentSheet>
    with SheetSubmit<RestoreStudentSheet> {
  FirstPeriod? _picked;

  Future<void> _submit(FirstPeriod? firstPeriod) async {
    final messenger = ScaffoldMessenger.of(context);
    await submitAndClose(() async {
      try {
        await widget.send(firstPeriod);
      } on ApiException catch (error) {
        // It became the activation day since the preview: read it again, it asks for the choice.
        if (error.code == firstPeriodRequiredCode) {
          ref.invalidate(joinPreviewProvider(widget.target));
        }
        rethrow;
      }
      messenger.showSuccess(widget.success);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final preview = ref.watch(joinPreviewProvider(widget.target));
    final data = preview.value;
    final error = submitError;
    final waiting =
        preview.isLoading || (data?.choiceRequired == true && _picked == null);

    return AppSheetFrame(
      title: l10n.groupLeftBringBack,
      subtitle: widget.studentName,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.groupLeftBringBackMessage,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.s3),
          JoinPreviewBlock(
            target: widget.target,
            picked: _picked,
            enabled: !submitting && !isReadOnly,
            onChanged: (period) {
              _picked = period;
              clearSubmitError();
            },
          ),
          if (error != null) ...[
            const SizedBox(height: AppSpacing.s3),
            AppErrorPlate(
              message: formReasonMessage(
                l10n,
                error,
                fallback: widget.errorFallback,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: l10n.groupLeftBringBack,
            loading: submitting,
            locked: isReadOnly,
            onPressed: submitting || waiting
                ? null
                : () => _submit(data?.toSend(_picked)),
          ),
        ],
      ),
    );
  }
}
