import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/core_deps.dart';
import '../domain/domain.dart';
import 'album_repository.dart';
import 'photo_repository.dart';

/// Repositories and the live data every feature reads.
abstract final class DataDeps {
  static final albumRepository = Provider<AlbumRepository>(
    (ref) => AlbumRepository(
      db: ref.watch(CoreDeps.database),
      files: ref.watch(CoreDeps.photoFileStore),
      clock: ref.watch(CoreDeps.clock),
    ),
    name: 'albumRepository',
  );

  static final photoRepository = Provider<PhotoRepository>(
    (ref) => PhotoRepository(
      db: ref.watch(CoreDeps.database),
      files: ref.watch(CoreDeps.photoFileStore),
      clock: ref.watch(CoreDeps.clock),
    ),
    name: 'photoRepository',
  );

  static final albumSummaries = StreamProvider<List<AlbumSummary>>(
    (ref) => ref.watch(albumRepository).watchSummaries(),
    name: 'albumSummaries',
  );

  static final album = StreamProvider.autoDispose.family<Album?, int>(
    (ref, id) => ref.watch(albumRepository).watchAlbum(id),
    name: 'album',
  );

  static final photos =
      StreamProvider.autoDispose.family<List<ProgressPhoto>, PhotoScope>(
    (ref, scope) => ref.watch(photoRepository).watchPhotos(scope),
    name: 'photos',
  );

  static final photo = StreamProvider.autoDispose.family<ProgressPhoto?, int>(
    (ref, id) => ref.watch(photoRepository).watchPhoto(id),
    name: 'photo',
  );
}
