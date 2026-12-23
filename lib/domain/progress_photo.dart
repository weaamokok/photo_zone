/// One progress photo.
///
/// The image lives in the app's own storage under [fileName]; it never
/// points at a camera or picker cache, so it survives app updates.
class ProgressPhoto {
  const ProgressPhoto({
    required this.id,
    required this.fileName,
    required this.takenAt,
    this.albumId,
    this.note,
  });

  final int id;

  /// Null while the photo is unsorted.
  final int? albumId;

  /// Name of the image file inside the photo store.
  final String fileName;

  /// When the photo was taken; the timeline and comparisons sort by this.
  final DateTime takenAt;

  final String? note;

  @override
  bool operator ==(Object other) =>
      other is ProgressPhoto &&
      other.id == id &&
      other.albumId == albumId &&
      other.fileName == fileName &&
      other.takenAt == takenAt &&
      other.note == note;

  @override
  int get hashCode => Object.hash(id, albumId, fileName, takenAt, note);

  @override
  String toString() => 'ProgressPhoto($id, album: $albumId, $takenAt)';
}
