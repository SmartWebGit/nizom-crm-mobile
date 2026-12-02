import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/database/app_database.dart';

/// The app's database in memory, closed when the test ends. Override `appDatabaseProvider` with it.
AppDatabase memoryDatabase() {
  // Every test opens its own database on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final database = AppDatabase(NativeDatabase.memory());
  addTearDown(database.close);
  return database;
}
