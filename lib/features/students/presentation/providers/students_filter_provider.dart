import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status.dart';
import 'package:nizom_crm_mobile/features/students/domain/students_filter.dart';

/// Each setter builds the filter anew: a copyWith cannot set a field back to null ("All").
class StudentsFilterController extends Notifier<StudentsFilter> {
  @override
  StudentsFilter build() => const StudentsFilter();

  void setStatus(GroupStatus? value) => state = StudentsFilter(
    status: value,
    payment: state.payment,
    groupId: state.groupId,
    courseId: state.courseId,
    gender: state.gender,
  );

  void setPayment(PaymentStatus? value) => state = StudentsFilter(
    status: state.status,
    payment: value,
    groupId: state.groupId,
    courseId: state.courseId,
    gender: state.gender,
  );

  void setGroup(int? value) => state = StudentsFilter(
    status: state.status,
    payment: state.payment,
    groupId: value,
    courseId: state.courseId,
    gender: state.gender,
  );

  void setCourse(int? value) => state = StudentsFilter(
    status: state.status,
    payment: state.payment,
    groupId: state.groupId,
    courseId: value,
    gender: state.gender,
  );

  void setGender(Gender? value) => state = StudentsFilter(
    status: state.status,
    payment: state.payment,
    groupId: state.groupId,
    courseId: state.courseId,
    gender: value,
  );

  void reset() => state = const StudentsFilter();
}

final studentsFilterProvider =
    NotifierProvider.autoDispose<StudentsFilterController, StudentsFilter>(
      StudentsFilterController.new,
    );
