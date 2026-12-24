import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_logs.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_history_menu_item.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/providers/audit_providers.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/login_attempt_tile.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_preview_list.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// "Последние входы" on an employee's card: when they signed in, from what and how it ended, so a
/// strange device or a run of wrong passwords is seen at once. For those who read the change
/// history; nobody else sees the section.
class RecentLoginsSection extends ConsumerWidget {
  const RecentLoginsSection({super.key, required this.userId});

  /// The id the login log is kept by; an employee's own id is their user id.
  final int userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!canViewAuditHistory(ref.watch(currentRoleProvider))) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return DeskSection(
      title: l10n.employeeRecentLogins,
      child: AsyncBlock<List<LoginLog>>(
        value: ref.watch(recentLoginsProvider(userId)),
        loading: const SkeletonTileList(itemCount: 2, avatar: false),
        onRetry: () => ref.invalidate(recentLoginsProvider(userId)),
        data: (logs) => logs.isEmpty
            ? EmptyState(
                message: l10n.employeeNoLogins,
                icon: LucideIcons.logIn,
              )
            : DeskPreviewList(
                showAllLabel: l10n.deskShowAll,
                rows: [for (final log in logs) LoginAttemptTile(log: log)],
              ),
      ),
    );
  }
}
