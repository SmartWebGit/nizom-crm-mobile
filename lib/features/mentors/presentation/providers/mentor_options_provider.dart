import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/mentors/data/mentors_repository.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_option.dart';

/// Every teacher, for the pickers. Loaded when a picker shows up, and dropped when nobody watches it.
final mentorOptionsProvider = FutureProvider.autoDispose<List<MentorOption>>(
  (ref) => ref.watch(mentorsRepositoryProvider).getSimple(),
);
