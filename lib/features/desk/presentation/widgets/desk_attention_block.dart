import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/providers/desk_providers.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_alert_section.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_section.dart';
import 'package:nizom_crm_mobile/features/reports/domain/attention_item.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_attention_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// "Needs attention" on the staff home: the first points of the branch's list, the critical ones
/// first, and "Show all" for the screen. Points the home already has a block for ([shownElsewhere],
/// the server's keys) are left out here. Nothing to say draws nothing.
class DeskAttentionBlock extends ConsumerWidget {
  const DeskAttentionBlock({super.key, required this.shownElsewhere});

  final Set<String> shownElsewhere;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DeskAlertSection<List<AttentionItem>>(
      title: context.l10n.reportsAttentionTitle,
      value: ref.watch(attentionProvider),
      onRetry: () => ref.invalidate(attentionProvider),
      data: (all) => _points(context, all),
    );
  }

  Widget _points(BuildContext context, List<AttentionItem> all) {
    final l10n = context.l10n;
    final items = [
      for (final item in all)
        if (!shownElsewhere.contains(item.key)) item,
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return DeskSection(
      title: l10n.reportsAttentionTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, item) in items.take(deskPreviewRows).indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.s1h),
            ReportAttentionRow(item: item),
          ],
          if (items.length > deskPreviewRows) ...[
            const SizedBox(height: AppSpacing.s2),
            AppButton(
              label: l10n.deskShowAll(all.length),
              variant: AppButtonVariant.outline,
              size: AppButtonSize.medium,
              onPressed: () => context.push(AppRoutes.reportsAttention),
            ),
          ],
        ],
      ),
    );
  }
}
