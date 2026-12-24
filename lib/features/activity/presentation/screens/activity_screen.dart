import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/activity_type.dart';
import 'package:nizom_crm_mobile/core/enums/activity_type_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/activity/domain/activity_item.dart';
import 'package:nizom_crm_mobile/features/activity/presentation/providers/activity_providers.dart';
import 'package:nizom_crm_mobile/features/activity/presentation/widgets/activity_row.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_list_screen.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
const _skeletonItem = ActivityItem(
  id: 0,
  type: 'wallet_topup',
  title: 'Wallet top-up',
  description: 'A student topped up the wallet by 450 somoni',
  actorName: 'Madina Rakhimova',
);

/// "Activity" of the branch (from "More" → "Reports"): what happened lately, newest first, read
/// only, narrowed by the kind of event. The words of each line come from the server as they are.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final page = ref.watch(activityProvider);
    final total = page.shownTotal;

    return AppListScreen(
      title: l10n.activityTitle,
      subtitle: total == null ? null : l10n.activityCount(total),
      filters: AppFilterBar(
        chips: [
          FilterOptionChip<ActivityType>(
            title: l10n.activityFilterType,
            value: ref.watch(activityTypeProvider),
            options: [
              for (final type in ActivityType.values)
                FilterOption(value: type, label: type.label(l10n)),
            ],
            onChanged: ref.read(activityTypeProvider.notifier).set,
          ),
        ],
      ),
      list: PagedListView<ActivityItem>(
        value: page,
        padding: AppListScreen.listPadding,
        separatorHeight: AppSpacing.s1h,
        emptyMessage: l10n.activityEmpty,
        placeholder: _skeletonItem,
        onRefresh: () => ref.refresh(activityProvider.future),
        onLoadMore: () => ref.read(activityProvider.notifier).loadMore(),
        itemKey: (item) => item.id,
        itemBuilder: (context, item) =>
            ActivityRow(item: item, skeleton: identical(item, _skeletonItem)),
      ),
    );
  }
}
