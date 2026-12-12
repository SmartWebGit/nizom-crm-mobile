import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/mentors/data/mentors_repository.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_option.dart';

/// Every teacher, for the pickers. Loaded when a picker shows up, and dropped when nobody watches it.
final mentorOptionsProvider = FutureProvider.autoDispose<List<MentorOption>>(
  (ref) => ref.watch(mentorsRepositoryProvider).getSimple(),
);

/// The teachers who still work here (`activeStatus` 0), for the group form: a dismissed one must not
/// be given a group. Sorted by name.
final activeMentorOptionsProvider =
    FutureProvider.autoDispose<List<MentorOption>>(
      (ref) => ref
          .watch(mentorsRepositoryProvider)
          .getActive(centerId: ref.watch(centerIdFilterProvider)),
    );
