import 'package:drift/drift.dart';

import '../core/database/app_database.dart';
import '../core/storage/photo_file_store.dart';
import '../domain/domain.dart';
import 'mappers.dart';

class AlbumRepository {
  AlbumRepository({
    required this._db,
    required this._files,
    required this._clock,
  });

  final AppDatabase _db;
  final PhotoFileStore _files;
  final DateTime Function() _clock;

  /// Every album, newest first, with its photo count and timeline bookends.
  Stream<List<AlbumSummary>> watchSummaries() {
    final albums = _db.albums;
    final photos = _db.photos;
    final query = _db.select(albums).join([
      leftOuterJoin(photos, photos.albumId.equalsExp(albums.id)),
    ])
      ..orderBy([
        OrderingTerm.desc(albums.createdAt),
        OrderingTerm.desc(albums.id),
        OrderingTerm.asc(photos.takenAt),
        OrderingTerm.asc(photos.id),
      ]);

    return query.watch().map((rows) {
      final byAlbum = <int, ({Album album, List<ProgressPhoto> photos})>{};
      for (final row in rows) {
        final album = row.readTable(albums).toDomain();
        final entry = byAlbum.putIfAbsent(
          album.id,
          () => (album: album, photos: <ProgressPhoto>[]),
        );
        final photo = row.readTableOrNull(photos);
        if (photo != null) entry.photos.add(photo.toDomain());
      }
      return [
        for (final entry in byAlbum.values)
          AlbumSummary(
            album: entry.album,
            photoCount: entry.photos.length,
            firstPhoto: entry.photos.firstOrNull,
            recentPhotos: entry.photos.reversed
                .take(AlbumSummary.recentCount)
                .toList(),
          ),
      ];
    });
  }

  /// One album, or null once it is deleted.
  Stream<Album?> watchAlbum(int id) {
    final query = _db.select(_db.albums)..where((a) => a.id.equals(id));
    return query.watchSingleOrNull().map((row) => row?.toDomain());
  }

  Future<Album> create({
    required String name,
    required int color,
    ReminderCadence reminder = ReminderCadence.none,
  }) async {
    final row = await _db.into(_db.albums).insertReturning(
          AlbumsCompanion.insert(
            name: name.trim(),
            color: color,
            reminder: reminder,
            createdAt: _clock(),
          ),
        );
    return row.toDomain();
  }

  Future<void> update(Album album) async {
    await (_db.update(_db.albums)..where((a) => a.id.equals(album.id))).write(
      AlbumsCompanion(
        name: Value(album.name.trim()),
        color: Value(album.color),
        reminder: Value(album.reminder),
      ),
    );
  }

  /// Deletes the album together with its photos and their files.
  Future<void> delete(int id) async {
    final photos = _db.photos;
    final fileNames = await _db.transaction(() async {
      final names = await (_db.selectOnly(photos)
            ..addColumns([photos.fileName])
            ..where(photos.albumId.equals(id)))
          .map((row) => row.read(photos.fileName)!)
          .get();
      await (_db.delete(_db.albums)..where((a) => a.id.equals(id))).go();
      return names;
    });
    // Files go after the rows, so a crash in between leaves orphan files
    // rather than rows that point at nothing.
    for (final name in fileNames) {
      await _files.delete(name);
    }
  }
}
