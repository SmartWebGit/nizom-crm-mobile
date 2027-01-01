import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentors_providers.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_card_tabs.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/widgets/mentor_more_button.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract_form.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/providers/payroll_contracts_providers.dart';
import 'package:nizom_crm_mobile/features/people/presentation/widgets/person_header.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_block_skeleton.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';

/// A teacher's card for the branch's staff: who it is with the phone at hand, then the tabs (the
/// work, the week, the details, the pay, the events); "⋯" changes, re-photos, uploads and deletes.
class MentorScreen extends ConsumerWidget {
  const MentorScreen({super.key, required this.mentorId, this.now});

  final int mentorId;

  /// Dushanbe wall clock; tests pass a fixed one.
  final DateTime? now;

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(mentorOverviewProvider(mentorId))
      ..invalidate(payrollContractsProvider(PayrollSubject.mentor(mentorId)));
    try {
      final _ = await ref.refresh(mentorDetailProvider(mentorId).future);
    } on Object {
      // The screen shows the error with "Retry"; the pull gesture just ends.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (mentorId <= 0) {
      return Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          leadingWidth: AppBackButton.width,
          title: Text(l10n.mentorCardTitle),
        ),
        body: EmptyState(message: l10n.errorNotFound),
      );
    }
    final detail = ref.watch(mentorDetailProvider(mentorId));
    final mentor = detail.value;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.mentorCardTitle),
        actions: [
          if (mentor != null && MentorMoreButton.visibleFor(ref))
            MentorMoreButton(mentor: mentor),
        ],
      ),
      body: AsyncValueView<MentorProfile>(
        value: detail,
        onRetry: () => ref.invalidate(mentorDetailProvider(mentorId)),
        loading: ListView(
          padding: context.screenPadding,
          children: const [
            ProfileBlockSkeleton(lines: 2),
            SizedBox(height: AppSpacing.s4),
            ProfileBlockSkeleton(lines: 3),
          ],
        ),
        data: (mentor) => AppRefresh(
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: context.screenPadding,
            children: [
              PersonHeader(
                id: mentor.id,
                name: mentor.fullName,
                imageUrl: mentor.imageUrl,
                status: mentor.activeStatus,
                phone: mentor.phone,
              ),
              const SizedBox(height: AppSpacing.s4),
              MentorCardTabs(mentor: mentor, now: now),
            ],
          ),
        ),
      ),
    );
  }
}
