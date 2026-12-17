import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_record.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/providers/audit_providers.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_history_entry.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "History" of one record (a student, a group, a teacher, an employee...): every change ever made
/// to it, newest first, 20 at a time. Manager and SuperAdmin only (`AppAction.auditView`), so the
/// menu item that opens it is shown to them alone.
class AuditHistorySheet extends ConsumerWidget {
  const AuditHistorySheet({
    super.key,
    required this.target,
    required this.title,
  });

  final AuditTarget target;

  /// What the record is called on its card.
  final String title;

  static Future<void> show(
    BuildContext context, {
    required String entityType,
    required int entityId,
    required String title,
  }) => showAppSheet<void>(
    context,
    builder: (_) => AuditHistorySheet(
      target: (entityType: entityType, entityId: entityId),
      title: title,
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = auditHistoryProvider(target);
    return AppSheetFrame(
      title: l10n.auditHistoryTitle,
      subtitle: title,
      child: AsyncBlock<PagedState<AuditRecord>>(
        value: ref.watch(provider),
        onRetry: () => ref.invalidate(provider),
        isEmpty: (page) => page.items.isEmpty,
        emptyMessage: l10n.auditHistoryEmpty,
        loading: const SkeletonTileList(avatar: false),
        data: (page) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final record in page.items) ...[
              AuditHistoryEntry(record: record),
              const SizedBox(height: AppSpacing.s2),
            ],
            if (page.loadMoreError != null) ...[
              Text(l10n.auditDetailError),
              const SizedBox(height: AppSpacing.s2),
            ],
            if (page.hasNextPage)
              AppButton(
                // After a failed page the same key tries it again.
                label: page.loadMoreError != null
                    ? l10n.retry
                    : l10n.auditHistoryMore,
                variant: AppButtonVariant.outline,
                loading: page.isLoadingMore,
                onPressed: () => ref.read(provider.notifier).loadMore(),
              ),
          ],
        ),
      ),
    );
  }
}
