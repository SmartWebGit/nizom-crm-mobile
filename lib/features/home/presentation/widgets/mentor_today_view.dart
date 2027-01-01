import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/platform/clock_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_today.dart';
import 'package:nizom_crm_mobile/features/home/presentation/providers/mentor_today_provider.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_attention_row.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_bell.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_counters.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_header.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_hero_card.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_lesson_row.dart';
import 'package:nizom_crm_mobile/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_state_fade.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/fade_slide_in.dart';
import 'package:nizom_crm_mobile/shared/widgets/list_entrance.dart';
import 'package:nizom_crm_mobile/shared/widgets/scroll_reveal.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_scroll_host.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The mentor's "Today" (DESIGN.md, "Экраны · Сегодня"): header, three counters, the lesson going
/// on (or next) as a blue hero card with "Open journal", today's lessons, and what needs
/// attention. One scroll, pull to refresh; loading is the shape of the rows.
class MentorTodayView extends ConsumerStatefulWidget {
  const MentorTodayView({super.key, required this.user});

  final AuthUser user;

  @override
  ConsumerState<MentorTodayView> createState() => _MentorTodayViewState();
}

class _MentorTodayViewState extends ConsumerState<MentorTodayView> {
  /// The "Needs attention" divider: the "unmarked" counter scrolls to it.
  final _attentionKey = GlobalKey();

  void _openJournal(
    BuildContext context,
    int groupId, {
    int? lessonId,
    DateTime? date,
  }) => context.push(
    AppRoutes.groupJournal(groupId, lessonId: lessonId, date: date),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(mentorTodayProvider);
    final now =
        ref.watch(liveClockProvider).value ?? ref.watch(clockNowProvider)();

    Future<void> refresh() async {
      ref
        ..invalidate(mentorDashboardProvider)
        ..invalidate(unreadNotificationsCountProvider);
      await ref.read(mentorTodayProvider.future);
    }

    final (Object stateKey, Widget body) = today.when(
      skipLoadingOnRefresh: true,
      // Its source is re-read on return to the app: the lessons stay on screen meanwhile.
      skipLoadingOnReload: true,
      loading: () =>
          ('loading', const SkeletonTileList(itemCount: 4, avatar: false)),
      error: (error, _) => (
        'error',
        ErrorState(
          message: errorMessage(l10n, error),
          onRetry: () => ref
            ..invalidate(mentorDashboardProvider)
            ..invalidate(mentorTodayProvider),
        ),
      ),
      data: (data) => ('data', _content(context, data.at(now))),
    );

    return AppRefresh(
      onRefresh: refresh,
      child: SectionScrollHost(
        path: AppRoutes.home,
        builder: (context, controller) => ListView(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.screenPadding,
          children: [
            TodayHeader(user: widget.user, trailing: const TodayBell()),
            const SizedBox(height: AppSpacing.s3),
            AppStateFade(
              state: stateKey,
              animateIncoming: stateKey != 'data',
              child: body,
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, MentorToday data) {
    final l10n = context.l10n;
    final focus = data.focus;
    final rows = <Widget>[];
    var entranceIndex = 0;

    rows
      ..add(
        FadeSlideIn(
          index: entranceIndex++,
          child: TodayCounters(
            today: data,
            onLessonsTap: () => context.push(AppRoutes.profileSchedule),
            onUnmarkedTap: () => scrollToWidget(_attentionKey),
            onGroupsTap: () => context.go(AppRoutes.groups),
          ),
        ),
      )
      ..add(const SizedBox(height: AppSpacing.s3));

    if (focus != null) {
      rows
        ..add(
          FadeSlideIn(
            index: entranceIndex++,
            child: TodayHeroCard(
              lesson: focus,
              onOpenJournal: () => _openJournal(
                context,
                focus.groupId,
                lessonId: focus.lessonId,
              ),
            ),
          ),
        )
        ..add(const SizedBox(height: AppSpacing.s4));
    }

    if (data.lessons.isEmpty) {
      rows.add(
        FadeSlideIn(
          index: entranceIndex++,
          child: EmptyState(
            message: l10n.todayNoLessons,
            icon: LucideIcons.calendar,
            actionLabel: l10n.todayOpenSchedule,
            onAction: () => context.push(AppRoutes.profileSchedule),
          ),
        ),
      );
    } else {
      rows
        ..add(SectionDivider(label: l10n.todayLessonsSection))
        ..add(const SizedBox(height: AppSpacing.s2));
      for (final lesson in data.lessons) {
        rows.add(
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s1h),
            child: FadeSlideIn(
              index: entranceIndex++,
              child: TodayLessonRow(
                lesson: lesson,
                onTap: () => _openJournal(
                  context,
                  lesson.groupId,
                  lessonId: lesson.lessonId,
                ),
              ),
            ),
          ),
        );
      }
    }

    final attention = [
      for (final lesson in data.lessons)
        if (lesson.phase == TodayPhase.unmarked)
          (
            groupId: lesson.groupId,
            lessonId: lesson.lessonId,
            date: data.day,
            title: lesson.groupName,
            subtitle: '${l10n.dateToday} · ${l10n.todayAttendanceNotMarked}',
            adminOnly: false,
          ),
      for (final lesson in data.attention)
        (
          groupId: lesson.groupId,
          lessonId: lesson.lessonId,
          date: lesson.date,
          title: lesson.groupName,
          subtitle:
              '${formatDayGroup(l10n, lesson.date)} · ${lesson.adminOnly ? l10n.todayAttentionAdminOnly : l10n.todayAttendanceNotMarked}',
          adminOnly: lesson.adminOnly,
        ),
    ];
    final notListed = data.attentionTotal - data.attention.length;
    if (attention.isNotEmpty) {
      rows
        ..add(const SizedBox(height: AppSpacing.s3))
        ..add(
          SectionDivider(key: _attentionKey, label: l10n.todayAttentionSection),
        )
        ..add(const SizedBox(height: AppSpacing.s2));
      for (final item in attention) {
        rows.add(
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s1h),
            child: TodayAttentionRow(
              title: item.title,
              subtitle: item.subtitle,
              adminOnly: item.adminOnly,
              onTap: () => _openJournal(
                context,
                item.groupId,
                lessonId: item.lessonId,
                date: item.date,
              ),
            ),
          ),
        );
      }
      if (notListed > 0) {
        rows.add(
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s1),
            child: Text(
              l10n.todayAttentionMore(notListed),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        );
      }
    }

    return ListEntrance(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }
}
