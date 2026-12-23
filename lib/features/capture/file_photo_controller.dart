import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_deps.dart';
import '../../domain/domain.dart';

/// What the user picked for a photo before saving.
class FilePhotoDraft {
  const FilePhotoDraft({
    required this.albumId,
    required this.takenAt,
    this.saving = false,
  });

  final int? albumId;
  final DateTime takenAt;
  final bool saving;

  FilePhotoDraft copyWith({
    int? Function()? albumId,
    DateTime? takenAt,
    bool? saving,
  }) {
    return FilePhotoDraft(
      albumId: albumId == null ? this.albumId : albumId(),
      takenAt: takenAt ?? this.takenAt,
      saving: saving ?? this.saving,
    );
  }
}

/// Files a photo into an album, with its date and note.
class FilePhotoController extends Notifier<FilePhotoDraft> {
  FilePhotoController(this.photo);

  final ProgressPhoto photo;

  @override
  FilePhotoDraft build() =>
      FilePhotoDraft(albumId: photo.albumId, takenAt: photo.takenAt);

  /// Selects [albumId]; selecting the current album again unselects it.
  void toggleAlbum(int albumId) {
    state = state.copyWith(
      albumId: () => state.albumId == albumId ? null : albumId,
    );
  }

  void setTakenAt(DateTime takenAt) {
    state = state.copyWith(takenAt: takenAt);
  }

  /// Saves the draft and [note]; returns the album the photo ended up in.
  Future<int?> save({required String note}) async {
    final draft = state;
    state = draft.copyWith(saving: true);
    final photos = ref.read(DataDeps.photoRepository);
    try {
      if (draft.albumId != photo.albumId) {
        await photos.moveToAlbum([photo.id], draft.albumId);
      }
      if (draft.takenAt != photo.takenAt) {
        await photos.setTakenAt(photo.id, draft.takenAt);
      }
      if (note.trim() != (photo.note ?? '')) {
        await photos.setNote(photo.id, note);
      }
      return draft.albumId;
    } finally {
      if (ref.mounted) state = state.copyWith(saving: false);
    }
  }
}
