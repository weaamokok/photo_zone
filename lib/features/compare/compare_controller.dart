import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/domain.dart';
import 'compare_mode.dart';
import 'compare_pair.dart';

/// Opens a comparison of the photos in [scope], with the given photos if
/// they are known.
class CompareRequest {
  const CompareRequest(this.scope, {this.beforeId, this.afterId});

  final PhotoScope scope;
  final int? beforeId;
  final int? afterId;

  @override
  bool operator ==(Object other) =>
      other is CompareRequest &&
      other.scope == scope &&
      other.beforeId == beforeId &&
      other.afterId == afterId;

  @override
  int get hashCode => Object.hash(scope, beforeId, afterId);
}

class CompareState {
  const CompareState({
    this.beforeId,
    this.afterId,
    this.mode = CompareMode.sideBySide,
    this.side = CompareSide.after,
  });

  /// Null until chosen: [ComparePair.resolve] then uses the first or latest.
  final int? beforeId;
  final int? afterId;
  final CompareMode mode;
  final CompareSide side;

  CompareState copyWith({
    int? beforeId,
    int? afterId,
    CompareMode? mode,
    CompareSide? side,
  }) =>
      CompareState(
        beforeId: beforeId ?? this.beforeId,
        afterId: afterId ?? this.afterId,
        mode: mode ?? this.mode,
        side: side ?? this.side,
      );
}

class CompareController extends Notifier<CompareState> {
  CompareController(this.request);

  final CompareRequest request;

  @override
  CompareState build() =>
      CompareState(beforeId: request.beforeId, afterId: request.afterId);

  void setMode(CompareMode mode) => state = state.copyWith(mode: mode);

  void setSide(CompareSide side) => state = state.copyWith(side: side);

  /// Puts [photo] on the side being picked, in place of [current]'s photo
  /// there. Picking a photo already shown switches to its side instead.
  /// The earlier photo always stays before, so a pick that crosses the
  /// other side swaps them and keeps the picked one active.
  void pick(ProgressPhoto photo, ComparePair current) {
    if (current.contains(photo.id)) {
      setSide(photo.id == current.before.id ? CompareSide.before : CompareSide.after);
      return;
    }
    final (before, after) = switch (state.side) {
      CompareSide.before => (photo, current.after),
      CompareSide.after => (current.before, photo),
    };
    final next = ComparePair.resolve(
      [before, after],
      beforeId: before.id,
      afterId: after.id,
    )!;
    state = state.copyWith(
      beforeId: next.before.id,
      afterId: next.after.id,
      side: next.before.id == photo.id ? CompareSide.before : CompareSide.after,
    );
  }
}
