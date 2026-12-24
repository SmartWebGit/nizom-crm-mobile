import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/reports/domain/attention_item.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_attention_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Needs attention" (web `/reports/attention`): what in the branch needs a hand today — old debts,
/// absences in a row, small groups, lessons nobody marked held, overdue tasks, new applications,
/// fast-growing expenses — the critical ones first (red). A point opens the report with its rows.
class ReportAttentionScreen extends ConsumerWidget {
  const ReportAttentionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.reportsAttentionTitle),
      ),
      body: AppRefresh(
        onRefresh: () => ref.refresh(attentionProvider.future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.screenPadding,
          children: [
            AsyncBlock<List<AttentionItem>>(
              value: ref.watch(attentionProvider),
              onRetry: () => ref.invalidate(attentionProvider),
              isEmpty: (items) => items.isEmpty,
              emptyMessage: l10n.reportsAttentionEmpty,
              emptyIcon: LucideIcons.circleCheck,
              loading: const SkeletonTileList(avatar: false),
              data: (items) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, item) in items.indexed) ...[
                    if (index > 0) const SizedBox(height: AppSpacing.s1h),
                    ReportAttentionRow(item: item),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
