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

  /// Choose the album, date and note of a photo.
  static String filePhoto(int photoId) => '/file/$photoId';
}
