import 'progress_photo.dart';

/// The order a progress happened in, shared by every screen that walks a
/// timeline (compare, the player).
abstract final class Timeline {
  /// Oldest first by when each photo was taken. Photos taken at the same
  /// moment keep the order they were added in.
  static List<ProgressPhoto> oldestFirst(Iterable<ProgressPhoto> photos) =>
      [...photos]..sort(compare);

  static int compare(ProgressPhoto a, ProgressPhoto b) {
    final byTime = a.takenAt.compareTo(b.takenAt);
    return byTime != 0 ? byTime : a.id.compareTo(b.id);
  }
}
