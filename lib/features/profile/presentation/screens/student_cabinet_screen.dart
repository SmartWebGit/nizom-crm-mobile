import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/open_change_email.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_self_profile_section.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/subscription_readonly_banner.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The student's cabinet, opened from a row of the profile: figures, wallet, groups, mentor
/// comments, details and guardians.
class StudentCabinetScreen extends ConsumerWidget {
  const StudentCabinetScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(studentStudySummaryProvider);
    ref.invalidate(studentPaymentSummaryProvider);
    ref.invalidate(studentWalletAccountProvider);
    ref.invalidate(studentGroupsOverviewProvider);
    ref.invalidate(studentCommentsProvider);
    ref.invalidate(studentDetailProvider);
    try {
      final _ = await ref.refresh(userProfileProvider.future);
    } on Object {
      // The screen shows its own error with "Retry"; the pull gesture just ends.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final profile = ref.watch(userProfileProvider);
    final user = profile.value;
    final isReadOnly = ref.watch(isReadOnlyProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.profileCabinet),
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.screenPadding,
          children: [
            if (isReadOnly) ...[
              const SubscriptionReadOnlyBanner(),
              const SizedBox(height: AppSpacing.s4),
            ],
            if (user != null)
              StudentSelfProfileSection(
                studentId: user.id,
                fallbackEmail: user.email,
                onChangeEmail: isReadOnly
                    ? null
                    : () => openChangeEmail(context, user.email),
              )
            else if (profile.hasError)
              ErrorState(
                message: errorMessage(l10n, profile.error!),
                onRetry: () => ref.invalidate(userProfileProvider),
              )
            else
              const SkeletonTileList(itemCount: 4, avatar: false),
          ],
        ),
      ),
    );
  }
}
