import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/students/data/students_repository.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_form.dart';
import 'package:nizom_crm_mobile/features/students/presentation/providers/my_students_provider.dart';
import 'package:nizom_crm_mobile/features/subscription/presentation/providers/subscription_status_provider.dart';

final studentActionsProvider = Provider<StudentActions>(StudentActions.new);

/// What the staff do with a student's details: add, change, change the photo, delete. After each,
/// what shows the student reloads here, in one place: the list and the card.
class StudentActions {
  StudentActions(this._ref);

  final Ref _ref;

  StudentsRepository get _repository => _ref.read(studentsRepositoryProvider);

  Future<void> create(StudentForm form, {int? centerId}) async {
    await _repository.create(form, centerId: centerId);
    _ref
      ..invalidate(myStudentsProvider)
      ..invalidate(subscriptionStatusProvider);
  }

  Future<void> update(int id, StudentForm form) async {
    await _repository.update(id, form);
    _ref
      ..invalidate(studentDetailProvider(id))
      ..invalidate(myStudentsProvider);
  }

  Future<void> updatePhoto(int id, List<int> bytes, String fileName) async {
    await _repository.updatePhoto(id, bytes, fileName);
    _ref
      ..invalidate(studentDetailProvider(id))
      ..invalidate(myStudentsProvider);
  }

  /// Only the card shows the document, so the lists stay as they are.
  Future<void> updateDocument(int id, List<int> bytes, String fileName) async {
    await _repository.updateDocument(id, bytes, fileName);
    _ref.invalidate(studentDetailProvider(id));
  }

  /// The student's document file, to show or share.
  Future<Uint8List> document(int id) => _repository.document(id);

  Future<void> delete(int id) async {
    await _repository.delete(id);
    _ref
      ..invalidate(myStudentsProvider)
      ..invalidate(subscriptionStatusProvider);
  }
}
