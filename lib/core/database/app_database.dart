import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// A journal save that waits for a connection: one row per user and lesson (see `QueuedLesson`).
/// [body] is the JSON of `PATCH /Journal/lesson/{id}/batch`, kept as it will be sent.
@DataClassName('QueuedLessonRow')
class QueuedLessons extends Table {
  TextColumn get userId => text()();
  IntColumn get lessonId => integer()();
  IntColumn get groupId => integer()();
  TextColumn get body => text()();
  DateTimeColumn get queuedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {userId, lessonId};
}

/// The app's own database in the phone (drift, as in the team guide). Holds only what must survive
/// a restart and is not a secret: tokens stay in `flutter_secure_storage`.
@DriftDatabase(tables: [QueuedLessons])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// `nizom.sqlite` in the app's documents folder, opened on a background isolate.
  factory AppDatabase.inPhone() => AppDatabase(
    LazyDatabase(() async {
      final folder = await getApplicationDocumentsDirectory();
      return NativeDatabase.createInBackground(
        File('${folder.path}${Platform.pathSeparator}nizom.sqlite'),
      );
    }),
  );

  /// Bump with a migration step in [migration] whenever a table changes.
  @override
  int get schemaVersion => 1;
}

/// One database for the whole app. Tests override it with `AppDatabase(NativeDatabase.memory())`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.inPhone();
  ref.onDispose(database.close);
  return database;
});
