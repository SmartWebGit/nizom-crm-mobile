import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_periods_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_month_grid_body.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_month_skeleton.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';

/// Everything under the month bar in the month view. Works out the month (or the lesson block)
/// on screen, then hands it to [JournalMonthGridBody]: loading (skeleton), a failure with "Retry", or "no lessons" here,
/// the table there.
class JournalMonthBody extends ConsumerWidget {
  const JournalMonthBody({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final period = ref.watch(journalActivePeriodProvider(groupId));

    return period.when(
      loading: () => const JournalMonthSkeleton(),
      error: (error, _) {
        if (period.isLoading) return const JournalMonthSkeleton();
        return ErrorState(
          message: errorMessage(l10n, error),
          onRetry: () => ref
            ..invalidate(journalMonthsProvider(groupId))
            ..invalidate(journalBlocksProvider(groupId)),
        );
      },
      data: (active) {
        if (active == null) {
          return EmptyState(
            message: l10n.journalNoLessons,
            icon: LucideIcons.calendarX,
          );
        }
        return JournalMonthGridBody(groupId: groupId, period: active);
      },
    );
  }
}
