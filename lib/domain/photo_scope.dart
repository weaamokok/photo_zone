/// Which photos a screen shows.
///
/// A scope round-trips through a URL [segment], so routes can carry it
/// without passing objects through `extra`.
sealed class PhotoScope {
  const PhotoScope();

  /// Every photo, in any album or none.
  static const PhotoScope all = AllPhotos();

  /// Photos taken but not filed into an album yet.
  static const PhotoScope unsorted = UnsortedPhotos();

  /// Photos in one album.
  factory PhotoScope.album(int albumId) = AlbumPhotos;

  String get segment;

  /// Parses a [segment]; returns null for anything unknown.
  static PhotoScope? tryParse(String segment) {
    if (segment == all.segment) return all;
    if (segment == unsorted.segment) return unsorted;
    final albumId = int.tryParse(segment);
    return albumId == null ? null : AlbumPhotos(albumId);
  }
}

final class AllPhotos extends PhotoScope {
  const AllPhotos();

  @override
  String get segment => 'all';

  @override
  bool operator ==(Object other) => other is AllPhotos;

  @override
  int get hashCode => (AllPhotos).hashCode;
}

final class UnsortedPhotos extends PhotoScope {
  const UnsortedPhotos();

  @override
  String get segment => 'unsorted';

  @override
  bool operator ==(Object other) => other is UnsortedPhotos;

  @override
  int get hashCode => (UnsortedPhotos).hashCode;
}

final class AlbumPhotos extends PhotoScope {
  const AlbumPhotos(this.albumId);

  final int albumId;

  @override
  String get segment => '$albumId';

  @override
  bool operator ==(Object other) =>
      other is AlbumPhotos && other.albumId == albumId;

  @override
  int get hashCode => Object.hash(AlbumPhotos, albumId);
}
