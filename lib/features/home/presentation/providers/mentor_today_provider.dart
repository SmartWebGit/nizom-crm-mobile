import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_today.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';

/// The mentor's "Today", built from the dashboard and the Dushanbe clock at load time.
final mentorTodayProvider = FutureProvider.autoDispose<MentorToday>((
  ref,
) async {
  final dashboard = await ref.watch(mentorDashboardProvider.future);
  return MentorToday.from(dashboard, toDushanbe(DateTime.now()));
});
