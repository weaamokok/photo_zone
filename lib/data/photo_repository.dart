import 'dart:io';

import 'package:drift/drift.dart';

import '../core/database/app_database.dart';
import '../core/storage/photo_file_store.dart';
import '../domain/domain.dart';
import 'mappers.dart';

class PhotoRepository {
  PhotoRepository({
    required this._db,
    required this._files,
    required this._clock,
  });

  final AppDatabase _db;
  final PhotoFileStore _files;
  final DateTime Function() _clock;

  /// Photos in [scope], newest first.
  Stream<List<ProgressPhoto>> watchPhotos(PhotoScope scope) {
    final query = _db.select(_db.photos)
      ..where(
        (p) => switch (scope) {
          AllPhotos() => const Constant(true),
          UnsortedPhotos() => p.albumId.isNull(),
          AlbumPhotos(:final albumId) => p.albumId.equals(albumId),
        },
      )
      ..orderBy([
        (p) => OrderingTerm.desc(p.takenAt),
        (p) => OrderingTerm.desc(p.id),
      ]);
    return query.watch().map((rows) => [for (final r in rows) r.toDomain()]);
  }

  /// One photo, or null once it is deleted.
  Stream<ProgressPhoto?> watchPhoto(int id) {
    final query = _db.select(_db.photos)..where((p) => p.id.equals(id));
    return query.watchSingleOrNull().map((row) => row?.toDomain());
  }

  /// Copies [source] into app storage and records it.
  ///
  /// [source] can be a temporary file; the stored copy does not depend on it.
  Future<ProgressPhoto> addFromFile(
    File source, {
    int? albumId,
    DateTime? takenAt,
  }) async {
    final fileName = await _files.import(source);
    final now = _clock();
    try {
      final row = await _db.into(_db.photos).insertReturning(
            PhotosCompanion.insert(
              albumId: Value(albumId),
              fileName: fileName,
              takenAt: takenAt ?? now,
              createdAt: now,
            ),
          );
      return row.toDomain();
    } catch (_) {
      await _files.delete(fileName);
      rethrow;
    }
  }

  /// Files photos into [albumId], or back to unsorted when it is null.
  Future<void> moveToAlbum(Iterable<int> photoIds, int? albumId) async {
    await (_db.update(_db.photos)..where((p) => p.id.isIn(photoIds)))
        .write(PhotosCompanion(albumId: Value(albumId)));
  }

  Future<void> setNote(int photoId, String? note) async {
    final trimmed = note?.trim();
    await (_db.update(_db.photos)..where((p) => p.id.equals(photoId))).write(
      PhotosCompanion(
        note: Value(trimmed == null || trimmed.isEmpty ? null : trimmed),
      ),
    );
  }

  /// Corrects when a photo was taken, such as one imported from the library.
  Future<void> setTakenAt(int photoId, DateTime takenAt) async {
    await (_db.update(_db.photos)..where((p) => p.id.equals(photoId)))
        .write(PhotosCompanion(takenAt: Value(takenAt)));
  }

  /// Deletes the photos and their files.
  Future<void> delete(Iterable<int> photoIds) async {
    final ids = photoIds.toList();
    if (ids.isEmpty) return;
    final photos = _db.photos;
    final fileNames = await _db.transaction(() async {
      final names = await (_db.selectOnly(photos)
            ..addColumns([photos.fileName])
            ..where(photos.id.isIn(ids)))
          .map((row) => row.read(photos.fileName)!)
          .get();
      await (_db.delete(photos)..where((p) => p.id.isIn(ids))).go();
      return names;
    });
    for (final name in fileNames) {
      await _files.delete(name);
    }
  }

  File fileFor(ProgressPhoto photo) => _files.fileFor(photo.fileName);
}
