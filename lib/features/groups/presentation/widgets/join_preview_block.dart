import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/groups/data/join_preview_repository.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/join_preview.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/join_preview_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/join_first_period_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// What joining [target] today charges, before the "Add" or "Return" button: the choice "in full /
/// for the lessons left" when a new charge will be made, or a line saying the period is already
/// paid or invoiced. Several students: the course price, without discounts.
class JoinPreviewBlock extends ConsumerWidget {
  const JoinPreviewBlock({
    super.key,
    required this.target,
    required this.picked,
    required this.onChanged,
    this.enabled = true,
  });

  final JoinTarget target;
  final FirstPeriod? picked;
  final ValueChanged<FirstPeriod> onChanged;
  final bool enabled;

  /// "01.12.2026 – 31.12.2026": a period runs to the day before the next one starts.
  static String? _period(JoinPreviewOption option) {
    final from = option.periodStart;
    final next = option.periodEnd;
    if (from == null || next == null) return null;
    final to = next.subtract(const Duration(days: 1));
    return '${formatDate(from)} – ${formatDate(to)}';
  }

  /// The days, the lessons counted and, when the sum was rounded, the exact one.
  static String _detail(BuildContext context, JoinPreviewOption option) {
    final l10n = context.l10n;
    final left = option.lessonsLeft;
    final total = option.lessonsTotal;
    final exact = option.exactAmount;
    return [
      ?_period(option),
      if (left != null && total != null)
        l10n.groupFirstPeriodLessonsCount(left, total),
      if (exact != null && exact != option.amount)
        l10n.joinExactAmount(formatTjs(exact)),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final value = ref.watch(joinPreviewProvider(target));
    final several = target.studentId == null;

    return value.when(
      skipLoadingOnReload: false,
      loading: () => const SkeletonBox(height: 56),
      error: (e, _) => BlockErrorCard(
        message: errorMessage(l10n, e),
        onRetry: () => ref.invalidate(joinPreviewProvider(target)),
      ),
      data: (preview) {
        final shown = preview.shown(picked);
        final option = switch (shown) {
          FirstPeriod.full => preview.fullOption,
          FirstPeriod.lessons => preview.lessonsOption,
          null => null,
        };
        final billingStart = preview.fullOption?.periodStart;
        final lines = <String>[];
        if (preview.hasChoice) {
          if (option != null) lines.add(_detail(context, option));
        } else {
          final charge = preview.onlyCharge;
          final period = _period(charge) ?? '';
          final sum = formatTjs(charge.amount ?? 0);
          final discount = preview.discountAmount ?? 0;
          switch (preview.periodStatus) {
            case JoinPeriodStatus.paid:
              lines.add(l10n.joinPeriodPaid(period));
            case JoinPeriodStatus.invoiced:
              lines.add(l10n.joinPeriodInvoiced(period, sum));
            case JoinPeriodStatus.newCharge:
              lines.add(l10n.joinFirstPeriod(period, sum));
              final left = charge.lessonsLeft;
              final total = charge.lessonsTotal;
              lines.addAll([
                if (left != null && total != null)
                  l10n.groupFirstPeriodLessonsCount(left, total),
                if (discount > 0) l10n.joinDiscount(formatTjs(discount)),
              ]);
          }
        }
        if (several && preview.periodStatus == JoinPeriodStatus.newCharge) {
          lines.add(l10n.joinNoDiscounts);
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (preview.hasChoice) ...[
              JoinFirstPeriodChips(
                label: preview.choiceRequired && billingStart != null
                    ? (several
                          ? l10n.joinChoiceRequiredSeveral(
                              formatDate(billingStart),
                            )
                          : l10n.joinChoiceRequired(formatDate(billingStart)))
                    : l10n.joinChoiceOptional,
                value: shown,
                fullAmount: preview.fullOption?.amount,
                lessonsAmount: preview.lessonsOption?.amount,
                enabled: enabled,
                onChanged: onChanged,
              ),
              const SizedBox(height: AppSpacing.s1h),
            ],
            for (final line in lines)
              if (line.isNotEmpty) Text(line, style: muted),
          ],
        );
      },
    );
  }
}
