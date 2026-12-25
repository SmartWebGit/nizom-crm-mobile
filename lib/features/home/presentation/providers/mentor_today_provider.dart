import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/platform/clock_provider.dart';
import 'package:nizom_crm_mobile/features/home/data/mentor_today_repository.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_today.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';

/// The mentor's "Today": the dashboard, the day's lessons and the unmarked ones, loaded together
/// and built with the Dushanbe clock at load time. Invalidating it loads the lessons again;
/// invalidating [mentorDashboardProvider] does both.
final mentorTodayProvider = FutureProvider.autoDispose<MentorToday>((
  ref,
) async {
  final repository = ref.watch(mentorTodayRepositoryProvider);
  // `Future.wait` fails with the first error itself, so the screen still gets an `ApiException`.
  final loaded = await Future.wait<Object>([
    ref.watch(mentorDashboardProvider.future),
    repository.todayLessons(),
    repository.unmarkedLessons(),
  ]);
  return MentorToday.from(
    dashboard: loaded[0] as MentorDashboard,
    dayLessons: loaded[1] as List<DayLesson>,
    unmarked: loaded[2] as UnmarkedLessons,
    now: ref.read(clockNowProvider)(),
  );
});
