import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_zone_app/core/core_deps.dart';
import 'package:photo_zone_app/core/database/app_database.dart';

/// A fixed "now" so tests never depend on the wall clock.
final testNow = DateTime(2026, 12, 1, 9);

/// An in-memory database and a throwaway photo directory, wired into
/// [CoreDeps] overrides. Everything is cleaned up after the test.
class TestEnv {
  TestEnv._(this.db, this.photosDir, this.tempDir);

  final AppDatabase db;
  final Directory photosDir;
  final Directory tempDir;
  DateTime now = testNow;

  static Future<TestEnv> create() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final tempDir = await Directory.systemTemp.createTemp('photo_zone_test');
    final env = TestEnv._(
      AppDatabase(NativeDatabase.memory()),
      Directory('${tempDir.path}/photos'),
      tempDir,
    );
    addTearDown(() async {
      await env.db.close();
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    });
    return env;
  }

  List<Override> get overrides => [
        CoreDeps.database.overrideWithValue(db),
        CoreDeps.photosDirectory.overrideWithValue(photosDir),
        CoreDeps.clock.overrideWithValue(() => now),
      ];

  ProviderContainer container({List<Override> extra = const []}) {
    final container = ProviderContainer(overrides: [...overrides, ...extra]);
    addTearDown(container.dispose);
    return container;
  }

  /// A file outside the store, like the camera's temporary output.
  Future<File> tempPhoto([String name = 'camera.jpg']) async {
    final file = File('${tempDir.path}/cache/$name');
    await file.create(recursive: true);
    await file.writeAsBytes([0xff, 0xd8, 0xff, 0xd9]);
    return file;
  }
}
