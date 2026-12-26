import '../../core/format/dates.dart';
import '../../domain/domain.dart';

/// Two photos from one timeline, the earlier one first.
class ComparePair {
  const ComparePair._(this.before, this.after);

  final ProgressPhoto before;
  final ProgressPhoto after;

  int get daysApart => daysBetween(before.takenAt, after.takenAt);

  bool contains(int photoId) => before.id == photoId || after.id == photoId;

  /// The photos with [beforeId] and [afterId] when they are still in
  /// [photos], otherwise the first and the latest, so a deleted photo never
  /// leaves the screen empty. Null with fewer than two photos.
  static ComparePair? resolve(
    List<ProgressPhoto> photos, {
    int? beforeId,
    int? afterId,
  }) {
    if (photos.length < 2) return null;
    final timeline = Timeline.oldestFirst(photos);

    ProgressPhoto? find(int? id) {
      if (id == null) return null;
      for (final photo in timeline) {
        if (photo.id == id) return photo;
      }
      return null;
    }

    var before = find(beforeId) ?? timeline.first;
    var after = find(afterId) ?? timeline.last;
    if (before.id == after.id) {
      // Both sides fell back to one photo: take the other end.
      after = identical(before, timeline.last) ? timeline.first : timeline.last;
    }
    if (_isLater(before, after)) (before, after) = (after, before);
    return ComparePair._(before, after);
  }

  static bool _isLater(ProgressPhoto a, ProgressPhoto b) =>
      Timeline.compare(a, b) > 0;
}
