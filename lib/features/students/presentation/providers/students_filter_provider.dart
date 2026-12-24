import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status.dart';
import 'package:nizom_crm_mobile/features/students/domain/students_filter.dart';

/// Each setter builds the filter anew: a copyWith cannot set a field back to null ("All").
class StudentsFilterController extends Notifier<StudentsFilter> {
  @override
  StudentsFilter build() => const StudentsFilter();

  /// The current filter with the one chip changed; the others keep their value.
  void _set({
    GroupStatus? Function()? status,
    PaymentStatus? Function()? payment,
    int? Function()? groupId,
    int? Function()? courseId,
    Gender? Function()? gender,
    StudentAgeRange? Function()? age,
    int? Function()? birthYear,
  }) => state = StudentsFilter(
    status: status != null ? status() : state.status,
    payment: payment != null ? payment() : state.payment,
    groupId: groupId != null ? groupId() : state.groupId,
    courseId: courseId != null ? courseId() : state.courseId,
    gender: gender != null ? gender() : state.gender,
    age: age != null ? age() : state.age,
    birthYear: birthYear != null ? birthYear() : state.birthYear,
  );

  void setStatus(GroupStatus? value) => _set(status: () => value);

  void setPayment(PaymentStatus? value) => _set(payment: () => value);

  void setGroup(int? value) => _set(groupId: () => value);

  void setCourse(int? value) => _set(courseId: () => value);

  void setGender(Gender? value) => _set(gender: () => value);

  void setAge(StudentAgeRange? value) => _set(age: () => value);

  void setBirthYear(int? value) => _set(birthYear: () => value);

  void reset() => state = const StudentsFilter();
}

final studentsFilterProvider =
    NotifierProvider.autoDispose<StudentsFilterController, StudentsFilter>(
      StudentsFilterController.new,
    );
