import '../core/database/app_database.dart';
import '../domain/domain.dart';

extension AlbumRowMapper on AlbumRow {
  Album toDomain() => Album(
        id: id,
        name: name,
        color: color,
        reminder: reminder,
        createdAt: createdAt,
      );
}

extension PhotoRowMapper on PhotoRow {
  ProgressPhoto toDomain() => ProgressPhoto(
        id: id,
        albumId: albumId,
        fileName: fileName,
        takenAt: takenAt,
        note: note,
      );
}
