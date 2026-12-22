import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_preview.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/join_first_period_chips.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/transfer_student_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_error_plate.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// The money part of a transfer: "in full / for the lessons left" for the new group, each
/// student's card, or why the server refuses to count.
class TransferPreviewSection extends StatelessWidget {
  const TransferPreviewSection({
    super.key,
    required this.value,
    required this.shown,
    required this.single,
    required this.picked,
    required this.onPicked,
    required this.onRetry,
    this.enabled = true,
  });

  /// The preview for the current question.
  final AsyncValue<TransferPreview> value;

  /// What is on screen: the current answer, or the previous one of the same group while the
  /// current one is counted.
  final TransferPreview? shown;

  /// One student is moved: the two sums are theirs.
  final bool single;
  final FirstPeriod? picked;
  final ValueChanged<FirstPeriod> onPicked;
  final VoidCallback onRetry;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final refusal = value.error;
    final choiceRequired =
        picked == null &&
        refusal is ApiException &&
        refusal.code == firstPeriodRequiredCode;
    final options = shown?.students
        .map((student) => student.target)
        .nonNulls
        .where((target) => target.hasChoice)
        .firstOrNull;
    final shownPreview = shown;
    final counting = value.isLoading;
    const gap = SizedBox(height: AppSpacing.s3);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (choiceRequired || picked != null || options != null) ...[
          gap,
          JoinFirstPeriodChips(
            label: choiceRequired
                ? l10n.transferFirstPeriodRequired
                : l10n.transferFirstPeriodQuestion,
            value: picked ?? (choiceRequired ? null : FirstPeriod.lessons),
            // Several students each have their own sum: it is in their cards.
            fullAmount: single ? options?.fullAmount : null,
            lessonsAmount: single ? options?.lessonsAmount : null,
            enabled: enabled,
            onChanged: onPicked,
          ),
        ],
        if (refusal != null && !choiceRequired && !counting) ...[
          gap,
          AppErrorPlate(
            message: formReasonMessage(
              l10n,
              refusal,
              fallback: l10n.transferPreviewError,
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          AppButton(
            label: l10n.retry,
            variant: AppButtonVariant.outline,
            size: AppButtonSize.medium,
            onPressed: onRetry,
          ),
        ],
        if (counting && shownPreview == null) ...[
          gap,
          const SkeletonBox(height: 120),
        ],
        if (shownPreview != null)
          for (final student in shownPreview.students) ...[
            gap,
            // Faded while the sums are being counted again.
            Opacity(
              opacity: counting ? 0.5 : 1,
              child: TransferStudentCard(student: student),
            ),
          ],
      ],
    );
  }
}
