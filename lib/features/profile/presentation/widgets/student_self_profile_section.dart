import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/gender_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/kpi_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/metric_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Signed-in student's self-profile blocks on `/profile`, ordered strictly per
/// `docs/design/profile-review.md`:
/// KPI 2x2 -> Wallet & payments summary -> My groups (current + collapsed past) ->
/// Mentor comments (secondary: 3 + All, hidden when empty) -> Profile & guardians.
class StudentSelfProfileSection extends ConsumerStatefulWidget {
  const StudentSelfProfileSection({
    super.key,
    required this.studentId,
    this.headerHasPhone = false,
    this.fallbackEmail,
    this.onChangeEmail,
  });

  final int studentId;
  final bool headerHasPhone;
  final String? fallbackEmail;
  final VoidCallback? onChangeEmail;

  @override
  ConsumerState<StudentSelfProfileSection> createState() =>
      _StudentSelfProfileSectionState();
}

class _StudentSelfProfileSectionState
    extends ConsumerState<StudentSelfProfileSection> {
  bool _showPastGroups = false;

  void _openGroup(BuildContext context, int groupId, {bool isCluster = false}) {
    if (isCluster || groupId <= 0) return;
    context.push('${AppRoutes.groups}/$groupId');
  }

  String _guardianLabel(AppLocalizations l10n, String relation) {
    return switch (relation.toLowerCase()) {
      'father' => l10n.guardianFather,
      'mother' => l10n.guardianMother,
      'grandfather' => l10n.guardianGrandfather,
      'grandmother' => l10n.guardianGrandmother,
      'brother' => l10n.guardianBrother,
      'sister' => l10n.guardianSister,
      'uncle' => l10n.guardianUncle,
      'aunt' => l10n.guardianAunt,
      _ => l10n.guardianOther,
    };
  }

  String? _birthdayWithAge(AppLocalizations l10n, DateTime? birthday) {
    if (birthday == null) return null;
    final formatted = formatDate(birthday);
    final age = ageFromBirthday(birthday);
    if (age == null || age <= 0) return formatted;
    return '$formatted (${l10n.profileAgeYears(age)})';
  }

  Future<void> _showAllCommentsSheet(
    BuildContext context,
    List<StudentJournalComment> comments,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, controller) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenH,
                  0,
                  AppSpacing.screenH,
                  AppSpacing.s3,
                ),
                child: Text(
                  l10n.studentMentorCommentsTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Expanded(
                child: ListView.separated(
                  controller: controller,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH,
                    0,
                    AppSpacing.screenH,
                    AppSpacing.s4,
                  ),
                  itemCount: comments.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: AppSpacing.s4),
                  itemBuilder: (_, index) =>
                      _buildCommentRow(theme, l10n, comments[index]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAllGroupsSheet(
    BuildContext context,
    List<StudentGroupOverviewItem> groups,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.35,
          maxChildSize: 0.85,
          builder: (_, controller) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenH,
                  0,
                  AppSpacing.screenH,
                  AppSpacing.s3,
                ),
                child: Text(
                  l10n.mentorMyGroups,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Expanded(
                child: ListView.separated(
                  controller: controller,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenH,
                    0,
                    AppSpacing.screenH,
                    AppSpacing.s4,
                  ),
                  itemCount: groups.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: AppSpacing.s4),
                  itemBuilder: (_, index) =>
                      _buildGroupRow(sheetContext, l10n, groups[index]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final id = widget.studentId;

    final summaryAsync = ref.watch(studentStudySummaryProvider(id));
    final paymentAsync = ref.watch(studentPaymentSummaryProvider(id));
    final walletBlockAsync = ref.watch(studentWalletBlockProvider(id));
    final groupsAsync = ref.watch(studentGroupsOverviewProvider(id));
    final commentsAsync = ref.watch(studentCommentsProvider(id));
    final detailAsync = ref.watch(studentDetailProvider(id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AsyncBlock<StudentStudySummary>(
          value: summaryAsync,
          onRetry: () {
            ref.invalidate(studentStudySummaryProvider(id));
            ref.invalidate(studentPaymentSummaryProvider(id));
          },
          loading: const _KpiGridSkeleton(),
          data: (summary) {
            final payment = paymentAsync.valueOrNull;
            final toPayValue = payment != null
                ? formatTjs(payment.totalDue)
                : l10n.notSpecified;
            final attendanceValue = summary.totalLessons > 0
                ? '${summary.attendanceRatePercent.round()}%'
                : l10n.notSpecified;
            final gradeValue = summary.averageGrade != null
                ? summary.averageGrade!.round().toString()
                : l10n.notSpecified;

            return KpiGrid(
              children: [
                MetricCard(
                  label: l10n.studentToPay,
                  value: toPayValue,
                  icon: Icons.payments_outlined,
                ),
                MetricCard(
                  label: l10n.studentActiveGroups,
                  value: summary.activeGroupsCount.toString(),
                  icon: Icons.groups_outlined,
                ),
                MetricCard(
                  label: l10n.studentAttendance,
                  value: attendanceValue,
                  icon: Icons.fact_check_outlined,
                ),
                MetricCard(
                  label: l10n.studentAverageGrade,
                  value: gradeValue,
                  icon: Icons.grade_outlined,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.s4),
        AsyncBlock<
          ({StudentWalletAccount? wallet, StudentPaymentSummary payment})
        >(
          value: walletBlockAsync,
          onRetry: () {
            ref.invalidate(studentWalletAccountProvider(id));
            ref.invalidate(studentPaymentSummaryProvider(id));
          },
          loading: const _BlockSkeleton(lines: 2),
          data: (block) => _buildWalletRowCard(
            theme,
            l10n,
            colors,
            block.wallet,
            block.payment,
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        AsyncBlock<List<StudentGroupOverviewItem>>(
          value: groupsAsync,
          onRetry: () => ref.invalidate(studentGroupsOverviewProvider(id)),
          isEmpty: (groups) => groups.isEmpty,
          emptyMessage: l10n.studentNoActiveGroups,
          emptyIcon: Icons.groups_outlined,
          loading: const _BlockSkeleton(lines: 3),
          data: (allGroups) {
            final current = allGroups
                .where((g) => g.isActiveMembership)
                .toList(growable: false);
            final past = allGroups
                .where((g) => !g.isActiveMembership)
                .toList(growable: false);
            return _buildGroupsCard(context, theme, l10n, current, past);
          },
        ),
        const SizedBox(height: AppSpacing.s4),
        AsyncBlock<List<StudentJournalComment>>(
          value: commentsAsync,
          onRetry: () => ref.invalidate(studentCommentsProvider(id)),
          isEmpty: (list) => list.isEmpty,
          isSecondary: true,
          loading: const _BlockSkeleton(lines: 3),
          data: (comments) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCommentsCard(context, theme, l10n, comments),
              const SizedBox(height: AppSpacing.s4),
            ],
          ),
        ),
        AsyncBlock<StudentProfileDetail>(
          value: detailAsync,
          onRetry: () => ref.invalidate(studentDetailProvider(id)),
          loading: const _BlockSkeleton(lines: 4),
          data: (student) => _buildDetailsCard(context, theme, l10n, student),
        ),
      ],
    );
  }

  Widget _buildWalletRowCard(
    ThemeData theme,
    AppLocalizations l10n,
    AppColors colors,
    StudentWalletAccount? wallet,
    StudentPaymentSummary payment,
  ) {
    final scheme = theme.colorScheme;
    final balanceText = wallet != null
        ? formatTjs(wallet.balance)
        : l10n.notSpecified;
    final toPayText = payment.totalDue > 0
        ? formatTjs(payment.totalDue)
        : l10n.studentAllPaid;

    // Payments tab is not yet implemented, so no chevron / tap action per P1-7 & P1-9.
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AppSizes.chip,
            height: AppSizes.chip,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primarySoft,
              borderRadius: AppRadius.mdBorder,
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              size: 20,
              color: colors.primaryText,
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.studentWalletAndPayments,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.s1),
                Wrap(
                  spacing: AppSpacing.s3,
                  runSpacing: AppSpacing.s1,
                  children: [
                    Text(
                      '${l10n.studentWalletBalance}: $balanceText',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${l10n.studentToPay}: $toPayText',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: payment.totalDue > 0
                            ? colors.errorText
                            : colors.successText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                if (wallet != null && !wallet.isActive) ...[
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    l10n.studentWalletInactive,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupsCard(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    List<StudentGroupOverviewItem> currentGroups,
    List<StudentGroupOverviewItem> pastGroups,
  ) {
    final scheme = theme.colorScheme;
    final preview = currentGroups.take(3).toList(growable: false);
    final hasMore = currentGroups.length > 3;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.mentorMyGroups,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (hasMore) ...[
                const SizedBox(width: AppSpacing.s2),
                TextButton(
                  onPressed: () => _showAllGroupsSheet(context, currentGroups),
                  style: TextButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    minimumSize: const Size(0, AppSizes.buttonSmall),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s2,
                    ),
                  ),
                  child: Text(l10n.showAll, maxLines: 1, softWrap: false),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          if (preview.isEmpty)
            Text(
              l10n.studentNoActiveGroups,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            )
          else
            for (var i = 0; i < preview.length; i++) ...[
              if (i > 0) const Divider(height: AppSpacing.s4),
              _buildGroupRow(context, l10n, preview[i]),
            ],
          if (pastGroups.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s3),
            InkWell(
              borderRadius: AppRadius.smBorder,
              onTap: () => setState(() => _showPastGroups = !_showPastGroups),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _showPastGroups ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.s1),
                    Flexible(
                      child: Text(
                        l10n.studentPastGroups(pastGroups.length),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_showPastGroups) ...[
              const SizedBox(height: AppSpacing.s2),
              for (var i = 0; i < pastGroups.length; i++) ...[
                if (i > 0) const Divider(height: AppSpacing.s4),
                _buildGroupRow(context, l10n, pastGroups[i]),
              ],
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildGroupRow(
    BuildContext context,
    AppLocalizations l10n,
    StudentGroupOverviewItem group,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isUnpaid = group.paymentStatus == 2;
    final canOpen = !group.isCluster && group.groupId > 0;
    final courseName = group.courseName.trim();
    final clusterName = group.clusterGroupName?.trim() ?? '';
    final attendanceText =
        '${l10n.studentAttendance}: ${group.attendanceRatePercent.round()}%';
    final subtitle = [
      if (courseName.isNotEmpty) courseName,
      if (group.isCluster && clusterName.isNotEmpty) clusterName,
      attendanceText,
      if (!group.isActiveMembership && group.leaveDate != null)
        formatDate(group.leaveDate),
    ].join(' · ');

    return InkWell(
      borderRadius: AppRadius.smBorder,
      onTap: canOpen
          ? () => _openGroup(context, group.groupId, isCluster: group.isCluster)
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          group.groupName,
                          style: theme.textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isUnpaid) ...[
                        const SizedBox(width: AppSpacing.s2),
                        StatusBadge(
                          label: l10n.studentUnpaid,
                          tone: StatusTone.error,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (canOpen) ...[
              const SizedBox(width: AppSpacing.s2),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCommentsCard(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    List<StudentJournalComment> comments,
  ) {
    final preview = comments.take(3).toList(growable: false);
    final hasMore = comments.length > 3;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.studentMentorCommentsTitle,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (hasMore) ...[
                const SizedBox(width: AppSpacing.s2),
                TextButton(
                  onPressed: () => _showAllCommentsSheet(context, comments),
                  style: TextButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    minimumSize: const Size(0, AppSizes.buttonSmall),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s2,
                    ),
                  ),
                  child: Text(l10n.showAll, maxLines: 1, softWrap: false),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          for (var i = 0; i < preview.length; i++) ...[
            if (i > 0) const Divider(height: AppSpacing.s4),
            _buildCommentRow(theme, l10n, preview[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildCommentRow(
    ThemeData theme,
    AppLocalizations l10n,
    StudentJournalComment comment,
  ) {
    final shortAuthor = formatShortName(comment.commentAuthorName);
    final meta = [
      if (comment.entryDate != null) formatDate(comment.entryDate),
      if (comment.groupName.trim().isNotEmpty) comment.groupName.trim(),
      if (shortAuthor.isNotEmpty) shortAuthor,
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          sanitizeBackendText(comment.comment),
          style: theme.textTheme.bodyMedium,
        ),
        if (meta.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            meta,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  Widget _buildDetailsCard(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    StudentProfileDetail student,
  ) {
    final scheme = theme.colorScheme;
    final emailValue = student.email ?? widget.fallbackEmail;
    final guardians = student.guardians;
    final showPhoneRow = !widget.headerHasPhone;
    final studentPhone = formatPhone(student.phone);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.studentProfileAndGuardiansTitle,
            style: theme.textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.s3),
          if (student.id > 0) ...[
            Text(
              l10n.profileId(student.id),
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const Divider(height: AppSpacing.s4),
          ],
          _StudentInfoRow(
            label: l10n.authUsername,
            value: student.username,
            placeholder: l10n.notSpecified,
          ),
          const Divider(height: AppSpacing.s4),
          if (showPhoneRow) ...[
            _StudentInfoRow(
              label: l10n.fieldPhone,
              value: studentPhone.isNotEmpty ? studentPhone : null,
              placeholder: l10n.notSpecified,
            ),
            const Divider(height: AppSpacing.s4),
          ],
          InkWell(
            borderRadius: AppRadius.smBorder,
            onTap: widget.onChangeEmail,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
              child: Row(
                children: [
                  Expanded(
                    child: _StudentInfoRow(
                      label: l10n.fieldEmail,
                      value: emailValue,
                      placeholder: l10n.notSpecifiedFeminine,
                    ),
                  ),
                  if (widget.onChangeEmail != null) ...[
                    const SizedBox(width: AppSpacing.s2),
                    Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                  ],
                ],
              ),
            ),
          ),
          const Divider(height: AppSpacing.s4),
          _StudentInfoRow(
            label: l10n.fieldBirthday,
            value: _birthdayWithAge(l10n, student.birthday),
            placeholder: l10n.notSpecified,
          ),
          const Divider(height: AppSpacing.s4),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.fieldGender,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              GenderBadge(gender: student.gender),
            ],
          ),
          const Divider(height: AppSpacing.s4),
          _StudentInfoRow(
            label: l10n.fieldAddress,
            value: student.address,
            placeholder: l10n.notSpecified,
          ),
          const Divider(height: AppSpacing.s4),
          _StudentInfoRow(
            label: l10n.studentRegistered,
            value: student.createdAt != null
                ? formatDate(student.createdAt)
                : null,
            placeholder: l10n.notSpecified,
          ),
          const Divider(height: AppSpacing.s5),
          Text(l10n.studentContactsTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.s2),
          if (guardians.isEmpty)
            Text(
              l10n.studentNoGuardians,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            )
          else
            for (var i = 0; i < guardians.length; i++) ...[
              if (i > 0) const Divider(height: AppSpacing.s4),
              _StudentInfoRow(
                label: _guardianLabel(l10n, guardians[i].relation),
                value: formatPhone(guardians[i].phoneNumber),
                placeholder: l10n.notSpecified,
              ),
            ],
        ],
      ),
    );
  }
}

class _StudentInfoRow extends StatelessWidget {
  const _StudentInfoRow({
    required this.label,
    required this.value,
    required this.placeholder,
  });

  final String label;
  final String? value;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final hasValue = value != null && value!.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.s1),
        Text(
          hasValue ? value! : placeholder,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: hasValue ? FontWeight.w500 : FontWeight.w400,
            color: hasValue ? scheme.onSurface : scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _KpiGridSkeleton extends StatelessWidget {
  const _KpiGridSkeleton();

  @override
  Widget build(BuildContext context) {
    return KpiGrid(
      children: const [
        SkeletonBox(height: 84, radius: AppRadius.lg),
        SkeletonBox(height: 84, radius: AppRadius.lg),
        SkeletonBox(height: 84, radius: AppRadius.lg),
        SkeletonBox(height: 84, radius: AppRadius.lg),
      ],
    );
  }
}

class _BlockSkeleton extends StatelessWidget {
  const _BlockSkeleton({required this.lines});

  final int lines;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(width: 140, height: 18),
          for (var i = 0; i < lines; i++) ...[
            const SizedBox(height: AppSpacing.s3),
            SkeletonBox(width: i.isEven ? 240 : 180, height: 14),
          ],
        ],
      ),
    );
  }
}
