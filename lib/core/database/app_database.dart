import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/reminder_cadence.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Albums, Photos])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The database file in the app's support directory.
  factory AppDatabase.onDevice() =>
      AppDatabase(driftDatabase(name: 'photo_zone'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
