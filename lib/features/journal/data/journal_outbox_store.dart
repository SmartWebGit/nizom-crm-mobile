import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/features/journal/domain/queued_lesson.dart';
import 'package:shared_preferences/shared_preferences.dart';

final journalOutboxStoreProvider = Provider<JournalOutboxStore>(
  (ref) => JournalOutboxStore(ref.watch(sharedPreferencesProvider)),
);

/// The queue of unsent journal saves, kept in the phone (SharedPreferences: marks and grades are
/// not secrets; tokens never go here). One entry per lesson and user.
class JournalOutboxStore {
  JournalOutboxStore(this._prefs);

  static const _key = 'journal_outbox_v1';

  final SharedPreferences _prefs;

  List<QueuedLesson> load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return const [];
    try {
      return [
        for (final item in jsonDecode(raw) as List)
          QueuedLesson.fromJson(Map<String, dynamic>.from(item as Map)),
      ];
    } on Object {
      // A broken value must not block the journal: start with an empty queue.
      return const [];
    }
  }

  Future<void> save(List<QueuedLesson> items) async {
    if (items.isEmpty) {
      await _prefs.remove(_key);
    } else {
      await _prefs.setString(
        _key,
        jsonEncode([for (final item in items) item.toJson()]),
      );
    }
  }
}
