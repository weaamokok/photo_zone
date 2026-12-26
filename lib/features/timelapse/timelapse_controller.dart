import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/domain.dart';
import 'playback_options.dart';

class TimelapseState {
  const TimelapseState({
    this.index = 0,
    this.playing = false,
    this.speed = PlaybackSpeed.normal,
    this.transition = FrameTransition.fade,
  });

  /// Position in the timeline, oldest first.
  final int index;
  final bool playing;
  final PlaybackSpeed speed;
  final FrameTransition transition;

  TimelapseState copyWith({
    int? index,
    bool? playing,
    PlaybackSpeed? speed,
    FrameTransition? transition,
  }) =>
      TimelapseState(
        index: index ?? this.index,
        playing: playing ?? this.playing,
        speed: speed ?? this.speed,
        transition: transition ?? this.transition,
      );
}

/// Steps through a timeline of [scope]'s photos on a loop, holding on the
/// latest before going round again.
///
/// It knows only how many photos there are, which the player passes in,
/// so the same clock can drive an export later.
class TimelapseController extends Notifier<TimelapseState> {
  TimelapseController(this.scope);

  final PhotoScope scope;

  Timer? _timer;
  int _count = 0;

  @override
  TimelapseState build() {
    ref.onDispose(() => _timer?.cancel());
    return const TimelapseState();
  }

  /// Plays [count] photos. From the latest it starts over, since playing
  /// from the end would only show the hold.
  void play(int count) {
    _count = count;
    if (count < 2) return;
    _timer?.cancel();
    state = state.copyWith(
      playing: true,
      index: state.index >= count - 1 ? 0 : state.index,
    );
    _schedule();
  }

  void pause() {
    _timer?.cancel();
    state = state.copyWith(playing: false);
  }

  void toggle(int count) => state.playing ? pause() : play(count);

  /// Shows one photo and stops there, as dragging a scrubber does.
  void seek(int index) {
    _timer?.cancel();
    state = state.copyWith(index: index, playing: false);
  }

  /// The timeline changed under the player, such as a photo deleted.
  void resize(int count) {
    _count = count;
    final index = state.index.clamp(0, count < 1 ? 0 : count - 1);
    if (count < 2) {
      _timer?.cancel();
      state = state.copyWith(index: index, playing: false);
    } else {
      state = state.copyWith(index: index);
    }
  }

  void cycleSpeed() => state = state.copyWith(speed: state.speed.next);

  void cycleTransition() =>
      state = state.copyWith(transition: state.transition.next);

  void _schedule() {
    final last = state.index == _count - 1;
    _timer = Timer(last ? state.speed.hold : state.speed.frame, _advance);
  }

  void _advance() {
    if (!ref.mounted || !state.playing || _count < 2) return;
    state = state.copyWith(index: (state.index + 1) % _count);
    _schedule();
  }
}
