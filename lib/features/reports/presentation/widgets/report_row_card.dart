import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_run.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/report_value_format.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One row of a report on a phone: a table row turned into a card. The first column (the name, the
/// day, the group's title) is the heading, a status column a badge beside it, the rest
/// "column — value" lines in the server's order. A row about a student or a group opens their card.
class ReportRowCard extends ConsumerWidget {
  const ReportRowCard({super.key, required this.columns, required this.row});

  final List<ReportColumn> columns;
  final ReportRow row;

  /// The card behind the row, for a role it is open to.
  String? _path(WidgetRef ref) {
    final link = row.ref;
    final role = ref.watch(currentRoleProvider);
    if (link == null || role == null) return null;
    final path = switch (link.type) {
      ReportRefType.student => AppRoutes.studentCard(link.id),
      ReportRefType.group => '${AppRoutes.groups}/${link.id}',
      ReportRefType.clusterGroup => AppRoutes.cohort(link.id),
    };
    return canAccessPath(role, path) ? path : null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (columns.isEmpty) return const SizedBox.shrink();
    final path = _path(ref);
    final head = columns.first;
    final statuses = [
      for (final column in columns.skip(1))
        if (column.type == ReportValueType.status)
          ?reportStatus(row.values[column.key]),
    ];

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
      onTap: path == null ? null : () => context.push(path),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  formatReportValue(l10n, head.type, row.values[head.key]),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              for (final status in statuses) ...[
                const SizedBox(width: AppSpacing.s2),
                StatusBadge(label: status.text, tone: status.tone),
              ],
              if (path != null) ...[
                const SizedBox(width: AppSpacing.s1),
                Icon(
                  LucideIcons.chevronRight,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.s1),
          for (final column in columns.skip(1))
            if (column.type != ReportValueType.status)
              FinanceLine(
                label: column.title,
                value: formatReportValue(
                  l10n,
                  column.type,
                  row.values[column.key],
                ),
                hint: row.isBelowBreakEven(column.key)
                    ? l10n.reportsBelowBreakEven
                    : null,
                color: row.isBelowBreakEven(column.key)
                    ? context.appColors.soft(AppTone.warning).foreground
                    : null,
              ),
        ],
      ),
    );
  }
}
