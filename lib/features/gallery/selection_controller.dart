import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/domain.dart';

/// Ids of the photos selected in one gallery. Empty means not selecting.
class SelectionController extends Notifier<Set<int>> {
  SelectionController(this.scope);

  final PhotoScope scope;

  @override
  Set<int> build() => const {};

  void toggle(int photoId) {
    state = state.contains(photoId)
        ? ({...state}..remove(photoId))
        : {...state, photoId};
  }

  void clear() => state = const {};

  /// Drops ids that are no longer shown, such as after a delete elsewhere.
  void retainOnly(Iterable<int> visibleIds) {
    final visible = visibleIds.toSet();
    if (state.every(visible.contains)) return;
    state = state.where(visible.contains).toSet();
  }
}
