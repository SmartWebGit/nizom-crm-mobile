import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Full list of the signed-in mentor's salary payouts (`GET /api/MyPayroll/records`).
class MentorSalaryScreen extends ConsumerWidget {
  const MentorSalaryScreen({super.key});

  (String, StatusTone) _statusBadge(AppLocalizations l10n, int status) {
    return switch (status) {
      1 => (l10n.salaryStatusCalculated, StatusTone.info),
      2 => (l10n.salaryStatusApproved, StatusTone.warning),
      3 => (l10n.salaryStatusPaid, StatusTone.success),
      _ => (l10n.salaryStatusDraft, StatusTone.neutral),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final payrollAsync = ref.watch(mentorPayrollProvider(null));
    final bottomPadding = MediaQuery.paddingOf(context).bottom + AppSpacing.s4;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mentorSalaryTitle)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(mentorPayrollProvider(null));
          await ref.read(mentorPayrollProvider(null).future);
        },
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            AppSpacing.s4,
            AppSpacing.screenH,
            bottomPadding,
          ),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            AsyncBlock<List<MentorSalaryItem>>(
              value: payrollAsync,
              onRetry: () => ref.invalidate(mentorPayrollProvider(null)),
              isEmpty: (list) => list.isEmpty,
              emptyMessage: l10n.mentorNoSalary,
              emptyIcon: Icons.payments_outlined,
              loading: const AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 140, height: 18),
                    SizedBox(height: AppSpacing.s3),
                    SkeletonBox(height: 44),
                    SizedBox(height: AppSpacing.s3),
                    SkeletonBox(height: 44),
                    SizedBox(height: AppSpacing.s3),
                    SkeletonBox(height: 44),
                  ],
                ),
              ),
              data: (items) {
                // The center name is only worth showing when the salary comes from several centers.
                final showCenter =
                    items.map((item) => item.centerName).toSet().length > 1;
                return AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0) const Divider(height: AppSpacing.s4),
                        _buildRow(l10n, theme, items[i], showCenter),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(
    AppLocalizations l10n,
    ThemeData theme,
    MentorSalaryItem item,
    bool showCenter,
  ) {
    final (label, tone) = _statusBadge(l10n, item.status);
    final period = formatMonthYear(l10n, item.month, item.year);
    final subtitleParts = [
      if (showCenter && item.centerName != null) item.centerName!,
      if (item.paidDate != null) formatDate(item.paidDate),
    ];

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(period, style: theme.textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(
                formatTjs(item.amount),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitleParts.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  subtitleParts.join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.s2),
        StatusBadge(label: label, tone: tone),
      ],
    );
  }
}
