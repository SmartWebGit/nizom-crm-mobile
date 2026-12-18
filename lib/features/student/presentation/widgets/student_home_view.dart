import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_bell.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_header.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_block_skeleton.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_recent_lesson.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_schedule.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_upcoming_lesson.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_next_lesson_card.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_recent_lesson_row.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_wallet_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/fade_slide_in.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The student's home, as the web's student desk: the header with the bell, the lesson going on
/// or the next one, the wallet in one row, and "Homework" from the newest past lessons. Each block
/// loads on its own; pull to refresh reloads all. Not on the canvas: built like the mentor's
/// "Today".
class StudentHomeView extends ConsumerWidget {
  const StudentHomeView({
    super.key,
    required this.user,
    required this.studentId,
  });

  final AuthUser user;
  final int studentId;

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(studentWalletAccountProvider(studentId))
      ..invalidate(studentPaymentSummaryProvider(studentId))
      ..invalidate(studentRecentLessonsProvider)
      ..invalidate(unreadNotificationsCountProvider);
    try {
      final _ = await ref.refresh(studentUpcomingLessonsProvider.future);
    } on Object {
      // The block shows its own error with "Retry"; the pull gesture just ends.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = dushanbeNow();
    void openSchedule() => context.go(AppRoutes.studentSchedule);

    return AppRefresh(
      onRefresh: () => _refresh(ref),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: context.screenPadding,
        children: [
          TodayHeader(user: user, trailing: const TodayBell()),
          const SizedBox(height: AppSpacing.s3),
          AsyncBlock<List<StudentUpcomingLesson>>(
            value: ref.watch(studentUpcomingLessonsProvider),
            onRetry: () => ref.invalidate(studentUpcomingLessonsProvider),
            isEmpty: (list) => list.isEmpty,
            emptyMessage: l10n.studentNoUpcomingLessons,
            emptyIcon: LucideIcons.calendar,
            loading: const ProfileBlockSkeleton(lines: 4),
            data: (lessons) {
              final entries = [
                for (final day in studentScheduleDays(lessons, now))
                  ...day.lessons,
              ];
              if (entries.isEmpty) return const SizedBox.shrink();
              final focus = entries.firstWhere(
                (entry) => entry.live,
                orElse: () => entries.first,
              );
              final groupId = focus.lesson.groupId;
              return StudentNextLessonCard(
                entry: focus,
                now: now,
                onOpenSchedule: openSchedule,
                onOpenGroup: groupId > 0
                    ? () => context.push('${AppRoutes.groups}/$groupId')
                    : null,
              );
            },
          ),
          const SizedBox(height: AppSpacing.s3),
          AsyncBlock<
            ({StudentWalletAccount? wallet, StudentPaymentSummary payment})
          >(
            value: ref.watch(studentWalletBlockProvider(studentId)),
            onRetry: () => ref
              ..invalidate(studentWalletAccountProvider(studentId))
              ..invalidate(studentPaymentSummaryProvider(studentId)),
            loading: const ProfileBlockSkeleton(lines: 1),
            data: (block) => StudentWalletTile(
              wallet: block.wallet,
              payment: block.payment,
              onTap: () => context.push(AppRoutes.studentWallet),
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          SectionDivider(label: l10n.studentHomeworkSection),
          const SizedBox(height: AppSpacing.s2),
          AsyncBlock<List<StudentRecentLesson>>(
            value: ref.watch(studentRecentLessonsProvider),
            onRetry: () => ref.invalidate(studentRecentLessonsProvider),
            isEmpty: (list) => list.isEmpty,
            emptyMessage: l10n.studentNoPastLessons,
            emptyIcon: LucideIcons.bookOpen,
            loading: const SkeletonTileList(avatar: false),
            data: (lessons) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, lesson) in lessons.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s1h),
                    child: FadeSlideIn(
                      index: index,
                      child: StudentRecentLessonRow(lesson: lesson, now: now),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
