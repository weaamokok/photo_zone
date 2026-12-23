import 'package:drift/drift.dart';

import '../../domain/reminder_cadence.dart';

@DataClassName('AlbumRow')
class Albums extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  IntColumn get color => integer()();
  TextColumn get reminder => textEnum<ReminderCadence>()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('PhotoRow')
class Photos extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Deleting an album deletes its photo rows; the repository removes the
  /// files.
  IntColumn get albumId => integer()
      .nullable()
      .references(Albums, #id, onDelete: KeyAction.cascade)();

  TextColumn get fileName => text().unique()();
  DateTimeColumn get takenAt => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}
