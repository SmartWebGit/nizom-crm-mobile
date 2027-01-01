import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/classrooms/data/classrooms_repository.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom_option.dart';

/// The branch's classrooms, for the group form. Loaded when the form opens, dropped after it.
final classroomOptionsProvider =
    FutureProvider.autoDispose<List<ClassroomOption>>(
      (ref) => ref
          .watch(classroomsRepositoryProvider)
          .getAll(centerId: ref.watch(centerIdFilterProvider)),
    );
