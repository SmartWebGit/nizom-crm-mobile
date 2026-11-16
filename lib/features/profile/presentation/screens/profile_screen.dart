import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/centers/presentation/providers/center_options_provider.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/center_picker_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/change_email_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/mentor_dashboard_section.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_header.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_header_skeleton.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_personal_info_card.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_row_tile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_self_profile_section.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/subscription_readonly_banner.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/update_profile_picture_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/kpi_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _openChangePhoto(
    BuildContext context,
    WidgetRef ref,
    UserProfile user,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final successMessage = context.l10n.updateProfilePictureSuccess;
    final updated = await UpdateProfilePictureSheet.show(
      context,
      currentImageUrl: user.imageUrl,
      userName: user.fullName,
    );
    if (updated) {
      ref.invalidate(userProfileProvider);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(successMessage)));
    }
  }

  Future<void> _openChangeEmail(
    BuildContext context,
    WidgetRef ref,
    String? currentEmail,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final successMessage = context.l10n.changeEmailSuccess;
    final changed = await ChangeEmailSheet.show(
      context,
      initialEmail: currentEmail,
    );
    if (changed) {
      ref.invalidate(userProfileProvider);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(successMessage)));
    }
  }

  String? _resolveCenterLabel(
    BuildContext context,
    WidgetRef ref,
    UserProfile? user,
  ) {
    if (user?.role != Role.superAdmin) return user?.centerName;
    final selectedCenterId = ref.watch(selectedCenterIdProvider);
    if (selectedCenterId == null) return context.l10n.allCenters;
    final options = ref.watch(centerOptionsProvider).valueOrNull;
    if (options != null) {
      for (final option in options) {
        if (option.id == selectedCenterId) return option.name;
      }
    }
    return user?.centerName ?? context.l10n.allCenters;
  }

  Future<void> _refreshAll(WidgetRef ref, UserProfile? user) async {
    if (user?.role == Role.mentor) {
      ref.invalidate(mentorDashboardProvider);
      ref.invalidate(mentorPayrollProvider(null));
    } else if (user?.role == Role.student && (user?.id ?? 0) > 0) {
      final id = user!.id;
      ref.invalidate(studentStudySummaryProvider(id));
      ref.invalidate(studentPaymentSummaryProvider(id));
      ref.invalidate(studentWalletAccountProvider(id));
      ref.invalidate(studentGroupsOverviewProvider(id));
      ref.invalidate(studentCommentsProvider(id));
      ref.invalidate(studentDetailProvider(id));
    }
    final _ = await ref.refresh(userProfileProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final profileAsync = ref.watch(userProfileProvider);
    final user = profileAsync.valueOrNull;
    final isReadOnly = ref.watch(isReadOnlyProvider);
    final authRole = ref.watch(currentRoleProvider);

    final bottomPadding =
        MediaQuery.paddingOf(context).bottom +
        ScreenInsets.floatingBarHeight +
        AppSpacing.s4;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            AppSpacing.s4,
            AppSpacing.s2,
            AppSpacing.s2,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.navProfile,
                  style: theme.textTheme.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                onPressed: () => context.push(AppRoutes.settings),
                tooltip: l10n.settings,
                icon: const Icon(Icons.settings_outlined),
                constraints: const BoxConstraints(
                  minWidth: AppSizes.buttonMedium,
                  minHeight: AppSizes.buttonMedium,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _refreshAll(ref, user),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                AppSpacing.s2,
                AppSpacing.screenH,
                bottomPadding,
              ),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (isReadOnly) ...[
                  const SubscriptionReadOnlyBanner(),
                  const SizedBox(height: AppSpacing.s4),
                ],
                if (user != null)
                  ..._buildProfileBody(context, ref, colors, user, isReadOnly)
                else if (profileAsync.hasError)
                  ErrorState(
                    message: errorMessage(l10n, profileAsync.error!),
                    onRetry: () => ref.invalidate(userProfileProvider),
                  )
                else
                  _ProfileSkeleton(role: authRole),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildProfileBody(
    BuildContext context,
    WidgetRef ref,
    AppColors colors,
    UserProfile user,
    bool isReadOnly,
  ) {
    final l10n = context.l10n;
    final isSuperAdmin = user.role == Role.superAdmin;
    final studentSummary = user.role == Role.student && user.id > 0
        ? ref.watch(studentStudySummaryProvider(user.id)).valueOrNull
        : null;
    final emailTap = isReadOnly
        ? null
        : () => _openChangeEmail(context, ref, user.email);
    final effectiveCenterLabel = _resolveCenterLabel(context, ref, user);

    return [
      ProfileHeader(
        profile: user,
        displayCenterName: effectiveCenterLabel,
        isStudying: studentSummary != null
            ? studentSummary.activeGroupsCount > 0
            : null,
        studyingSince: studentSummary?.studyingSince,
        onChangePhoto: isReadOnly
            ? null
            : () => _openChangePhoto(context, ref, user),
      ),
      if (isSuperAdmin) ...[
        const SizedBox(height: AppSpacing.s4),
        AppCard(
          padding: EdgeInsets.zero,
          child: ProfileRowTile(
            leadingIcon: Icons.business_outlined,
            iconBackground: colors.tinted(colors.subject(3).color),
            iconColor: colors.subject(3).text,
            title: l10n.fieldCenter,
            trailingText: effectiveCenterLabel ?? l10n.allCenters,
            showChevron: true,
            onTap: () => CenterPickerSheet.show(context),
          ),
        ),
      ],
      if (user.role == Role.mentor) ...[
        const SizedBox(height: AppSpacing.s4),
        const MentorDashboardSection(),
        const SizedBox(height: AppSpacing.s4),
        ProfilePersonalInfoCard(profile: user, onChangeEmail: emailTap),
      ] else if (user.role == Role.student && user.id > 0) ...[
        const SizedBox(height: AppSpacing.s4),
        StudentSelfProfileSection(
          studentId: user.id,
          headerHasPhone: (user.phoneNumber ?? '').trim().isNotEmpty,
          fallbackEmail: user.email,
          onChangeEmail: emailTap,
        ),
      ] else ...[
        const SizedBox(height: AppSpacing.s4),
        ProfilePersonalInfoCard(profile: user, onChangeEmail: emailTap),
      ],
    ];
  }
}

class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton({this.role});

  final Role? role;

  @override
  Widget build(BuildContext context) {
    final showKpiLayout = role == Role.mentor || role == Role.student;

    return SkeletonGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ProfileHeaderSkeleton(),
          const SizedBox(height: AppSpacing.s4),
          if (showKpiLayout) ...[
            KpiGrid(
              children: const [
                SkeletonBox(height: 84, radius: AppRadius.lg),
                SkeletonBox(height: 84, radius: AppRadius.lg),
                SkeletonBox(height: 84, radius: AppRadius.lg),
                SkeletonBox(height: 84, radius: AppRadius.lg),
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
          ],
          const _SkeletonLinesCard(widths: [140, 240, 190]),
          const SizedBox(height: AppSpacing.s4),
          const _SkeletonLinesCard(widths: [160, 220, 175]),
        ],
      ),
    );
  }
}

class _SkeletonLinesCard extends StatelessWidget {
  const _SkeletonLinesCard({required this.widths});

  final List<double> widths;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: widths[0], height: 18),
          for (var i = 1; i < widths.length; i++) ...[
            const SizedBox(height: AppSpacing.s3),
            SkeletonBox(width: widths[i], height: 14),
          ],
          const SizedBox(height: AppSpacing.s3),
          const SkeletonBox(height: 14),
        ],
      ),
    );
  }
}
