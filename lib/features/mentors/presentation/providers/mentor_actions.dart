import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/mentors/data/mentors_repository.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_form.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentor_options_provider.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/providers/mentors_providers.dart';

final mentorActionsProvider = Provider<MentorActions>(MentorActions.new);

/// What the staff do with a teacher's details: add, change, change the photo, give a document,
/// delete. After each, what shows the teacher reloads here, in one place.
class MentorActions {
  MentorActions(this._ref);

  final Ref _ref;

  MentorsRepository get _repository => _ref.read(mentorsRepositoryProvider);

  Future<void> create(MentorForm form, {int? centerId}) async {
    await _repository.create(form, centerId: centerId);
    _reloadList();
  }

  Future<void> update(int id, MentorForm form, {required int centerId}) async {
    await _repository.update(id, form, centerId: centerId);
    _reload(id);
  }

  Future<void> updatePhoto(int id, List<int> bytes, String fileName) async {
    await _repository.updatePhoto(id, bytes, fileName);
    _reload(id);
  }

  Future<void> updateDocument(int id, List<int> bytes, String fileName) async {
    await _repository.updateDocument(id, bytes, fileName);
    _reload(id);
  }

  /// The teacher's document file, to show or share.
  Future<Uint8List> document(int id) => _repository.getDocument(id);

  Future<void> delete(int id) async {
    await _repository.delete(id);
    _reloadList();
  }

  void _reload(int id) {
    _ref.invalidate(mentorDetailProvider(id));
    _reloadList();
  }

  /// The list, and the pickers of a group's form, which show the same teachers.
  void _reloadList() => _ref
    ..invalidate(mentorsProvider)
    ..invalidate(mentorOptionsProvider)
    ..invalidate(activeMentorOptionsProvider);
}
