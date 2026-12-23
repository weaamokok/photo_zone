import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database/app_database.dart';
import 'storage/photo_file_store.dart';

/// App-wide infrastructure. Tests override any of these.
abstract final class CoreDeps {
  /// Where photo files live. `main` resolves it before the app starts and
  /// overrides this provider.
  static final photosDirectory = Provider<Directory>(
    (ref) => throw UnimplementedError(
      'CoreDeps.photosDirectory must be overridden at startup',
    ),
    name: 'photosDirectory',
  );

  static final database = Provider<AppDatabase>((ref) {
    final db = AppDatabase.onDevice();
    ref.onDispose(db.close);
    return db;
  }, name: 'database');

  static final photoFileStore = Provider<PhotoFileStore>(
    (ref) => PhotoFileStore(root: ref.watch(photosDirectory)),
    name: 'photoFileStore',
  );

  /// The current time; tests pin it.
  static final clock = Provider<DateTime Function()>(
    (ref) => DateTime.now,
    name: 'clock',
  );
}
