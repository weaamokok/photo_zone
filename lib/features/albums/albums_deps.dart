import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_deps.dart';
import '../../domain/domain.dart';
import 'album_form_controller.dart';

abstract final class AlbumsDeps {
  /// The create/edit form; the argument is the album being edited, or null.
  static final form = NotifierProvider.autoDispose
      .family<AlbumFormController, AlbumFormState, Album?>(
    AlbumFormController.new,
    name: 'albumForm',
  );

  /// How many photos still wait for an album.
  static final unsortedCount = Provider.autoDispose<int>(
    (ref) => ref
            .watch(DataDeps.photos(PhotoScope.unsorted))
            .whenData((photos) => photos.length)
            .value ??
        0,
    name: 'unsortedCount',
  );
}
