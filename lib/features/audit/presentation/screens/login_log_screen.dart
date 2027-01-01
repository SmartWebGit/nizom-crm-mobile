import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/audit/domain/audit_logs.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/audit_labels.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/providers/audit_providers.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_journal_scaffold.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/login_log_row.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/login_log_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_chip_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

const _skeletonLogin = LoginLog(
  id: 0,
  userName: 'Employee Name',
  login: '900000000',
  result: LoginResult.success,
  ipAddress: '185.120.1.10',
);

/// "Login log": every sign-in attempt with its result; failed ones apart by one filter.
class LoginLogScreen extends ConsumerWidget {
  const LoginLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(auditLoginFilterProvider);
    final notifier = ref.read(auditLoginFilterProvider.notifier);
    final showBranch =
        ref.watch(currentRoleProvider) == Role.superAdmin &&
        ref.watch(centerIdFilterProvider) == null;
    return AuditJournalScaffold(
      title: l10n.auditLoginsTitle,
      hint: l10n.auditLoginsHint,
      period: filter.period,
      onPeriod: notifier.setPeriod,
      filters: [
        if (ref.watch(auditLoginUserProvider) case final user?)
          FilterOptionChip<int>(
            title: l10n.auditFilterUser,
            value: user.value,
            options: [FilterOption(value: user.value, label: user.label)],
            onChanged: (_) => ref.read(auditLoginUserProvider.notifier).clear(),
          ),
        if (ref.watch(auditLoginIpProvider) case final ip?)
          FilterOptionChip<String>(
            title: l10n.auditIp,
            value: ip.value,
            options: [FilterOption(value: ip.value, label: ip.label)],
            onChanged: (_) => ref.read(auditLoginIpProvider.notifier).clear(),
          ),
        FilterChipKey(
          label: l10n.auditLoginsFailedOnly,
          icon: ref.watch(auditFailedOnlyProvider).value == true
              ? LucideIcons.check
              : LucideIcons.shieldAlert,
          active: ref.watch(auditFailedOnlyProvider).value == true,
          semanticLabel: l10n.auditLoginsFailedOnly,
          onTap: () {
            final current = ref.read(auditFailedOnlyProvider).value == true;
            ref
                .read(auditFailedOnlyProvider.notifier)
                .setValue(current ? null : true);
          },
        ),
        FilterOptionChip<LoginResult>(
          title: l10n.auditLoginsFilterResult,
          value: filter.value,
          options: [
            for (final result in LoginResult.values)
              FilterOption(value: result, label: result.label(l10n)),
          ],
          onChanged: notifier.setValue,
        ),
      ],
      list: PagedListView<LoginLog>(
        value: ref.watch(loginLogsProvider),
        padding: const EdgeInsets.all(AppSpacing.screenH),
        separatorHeight: AppSpacing.s1h,
        emptyMessage: l10n.auditLoginsEmpty,
        placeholder: _skeletonLogin,
        onRefresh: () => ref.refresh(loginLogsProvider.future),
        onLoadMore: () => ref.read(loginLogsProvider.notifier).loadMore(),
        itemBuilder: (context, log) => LoginLogRow(
          log: log,
          showBranch: showBranch,
          onTap: () => LoginLogSheet.show(context, log),
        ),
      ),
    );
  }
}
