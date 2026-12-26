import '../domain/domain.dart';

/// Every path in the app. Screens navigate with these instead of building
/// strings, and routes carry ids, never objects.
abstract final class AppRoutes {
  static const albums = '/';
  static const allPhotos = '/photos';

  /// Photos in an album, or the unsorted ones.
  static String gallery(PhotoScope scope) => '/gallery/${scope.segment}';

  /// Full-screen photos in [scope], opened at [photoId].
  static String viewer(PhotoScope scope, int photoId) =>
      '/view/${scope.segment}/$photoId';

  /// Two photos in [scope] side by side; the first and latest unless given.
  static String compare(PhotoScope scope, {int? beforeId, int? afterId}) {
    final query = {
      if (beforeId != null) 'before': '$beforeId',
      if (afterId != null) 'after': '$afterId',
    };
    return Uri(
      path: '/compare/${scope.segment}',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }

  /// Every photo in [scope], oldest to latest, played as a flipbook.
  static String timelapse(PhotoScope scope) => '/play/${scope.segment}';

  /// The in-app camera, taking the next photo for an album.
  static String camera(int albumId) => '/camera/$albumId';

  /// Choose the album, date and note of a photo.
  static String filePhoto(int photoId) => '/file/$photoId';
}
