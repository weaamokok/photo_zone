import 'progress_photo.dart';
import 'reminder_cadence.dart';

/// A folder that holds one progress story, such as "Skin" or "Balcony garden".
class Album {
  const Album({
    required this.id,
    required this.name,
    required this.color,
    required this.reminder,
    required this.createdAt,
  });

  final int id;
  final String name;

  /// ARGB color value of the folder.
  final int color;

  final ReminderCadence reminder;
  final DateTime createdAt;

  Album copyWith({String? name, int? color, ReminderCadence? reminder}) {
    return Album(
      id: id,
      name: name ?? this.name,
      color: color ?? this.color,
      reminder: reminder ?? this.reminder,
      createdAt: createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Album &&
      other.id == id &&
      other.name == name &&
      other.color == color &&
      other.reminder == reminder &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, name, color, reminder, createdAt);

  @override
  String toString() => 'Album($id, $name)';
}

/// An album with what its card needs: how many photos, where the timeline
/// started, and the latest few photos that peek out of the folder.
class AlbumSummary {
  const AlbumSummary({
    required this.album,
    required this.photoCount,
    this.firstPhoto,
    this.recentPhotos = const [],
  });

  /// How many of the latest photos a summary carries.
  static const recentCount = 3;

  final Album album;
  final int photoCount;
  final ProgressPhoto? firstPhoto;

  /// Up to [recentCount] photos, newest first.
  final List<ProgressPhoto> recentPhotos;

  ProgressPhoto? get latestPhoto => recentPhotos.firstOrNull;

  /// When the next photo is due, or null without a reminder or any photo.
  DateTime? get nextPhotoDue {
    final latest = latestPhoto;
    return latest == null ? null : album.reminder.nextDueAfter(latest.takenAt);
  }
}
