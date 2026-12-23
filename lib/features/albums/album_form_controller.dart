import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_deps.dart';
import '../../domain/domain.dart';

/// Why an album name was rejected. Add a rule by adding a value.
enum AlbumNameProblem {
  blank('Give your album a name'),
  tooLong('Keep the name under $maxAlbumNameLength characters');

  const AlbumNameProblem(this.message);

  final String message;
}

const maxAlbumNameLength = 60;

AlbumNameProblem? validateAlbumName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return AlbumNameProblem.blank;
  if (trimmed.length > maxAlbumNameLength) return AlbumNameProblem.tooLong;
  return null;
}

class AlbumFormState {
  const AlbumFormState({
    required this.color,
    required this.reminder,
    this.problem,
    this.saving = false,
  });

  final int color;
  final ReminderCadence reminder;
  final AlbumNameProblem? problem;
  final bool saving;

  AlbumFormState copyWith({
    int? color,
    ReminderCadence? reminder,
    AlbumNameProblem? Function()? problem,
    bool? saving,
  }) {
    return AlbumFormState(
      color: color ?? this.color,
      reminder: reminder ?? this.reminder,
      problem: problem == null ? this.problem : problem(),
      saving: saving ?? this.saving,
    );
  }
}

/// Creates an album, or edits [initial] when it is given.
class AlbumFormController extends Notifier<AlbumFormState> {
  AlbumFormController(this.initial);

  final Album? initial;

  @override
  AlbumFormState build() => AlbumFormState(
        color: initial?.color ?? AlbumPalette.defaultColor,
        reminder: initial?.reminder ?? ReminderCadence.none,
      );

  void selectColor(int color) => state = state.copyWith(color: color);

  void selectReminder(ReminderCadence reminder) =>
      state = state.copyWith(reminder: reminder);

  /// Saves under [name]; returns the saved album, or null when the name is
  /// rejected (see [AlbumFormState.problem]).
  Future<Album?> submit(String name) async {
    final problem = validateAlbumName(name);
    state = state.copyWith(problem: () => problem);
    if (problem != null || state.saving) return null;

    state = state.copyWith(saving: true);
    final albums = ref.read(DataDeps.albumRepository);
    try {
      final existing = initial;
      if (existing == null) {
        return await albums.create(
          name: name,
          color: state.color,
          reminder: state.reminder,
        );
      }
      final updated = existing.copyWith(
        name: name.trim(),
        color: state.color,
        reminder: state.reminder,
      );
      await albums.update(updated);
      return updated;
    } finally {
      if (ref.mounted) state = state.copyWith(saving: false);
    }
  }
}
