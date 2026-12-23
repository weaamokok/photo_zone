import '../../data/photo_repository.dart';
import '../../domain/domain.dart';
import 'photo_source.dart';

/// Turns a picked image into a stored progress photo.
class CaptureController {
  CaptureController({
    required this._source,
    required this._photos,
  });

  final PhotoSource _source;
  final PhotoRepository _photos;

  /// Picks from [source] and stores the photo in [albumId], or unsorted.
  ///
  /// Returns null when the user cancels.
  Future<ProgressPhoto?> capture(CaptureSource source, {int? albumId}) async {
    final file = await _source.pick(source);
    if (file == null) return null;
    return _photos.addFromFile(file, albumId: albumId);
  }
}
