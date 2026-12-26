import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_deps.dart';
import '../../domain/domain.dart';
import 'camera_deps.dart';
import 'camera_options.dart';
import 'camera_session.dart';

/// Where taking one photo is up to.
sealed class ShotPhase {
  const ShotPhase();
}

class Starting extends ShotPhase {
  const Starting();
}

class Unavailable extends ShotPhase {
  const Unavailable(this.problem);

  final CameraProblem problem;
}

class Framing extends ShotPhase {
  const Framing({this.lastShotFailed = false});

  final bool lastShotFailed;
}

class CountingDown extends ShotPhase {
  const CountingDown(this.secondsLeft);

  final int secondsLeft;
}

class Capturing extends ShotPhase {
  const Capturing();
}

/// The photo just taken, waiting for keep or retake.
class Reviewing extends ShotPhase {
  const Reviewing(this.shot);

  final File shot;
}

class Saving extends ShotPhase {
  const Saving();
}

class Saved extends ShotPhase {
  const Saved(this.photo);

  final ProgressPhoto photo;
}

class ShotState {
  const ShotState({
    this.options = const CameraOptions(),
    this.phase = const Starting(),
    this.lenses = const [],
  });

  final CameraOptions options;
  final ShotPhase phase;
  final List<CameraLens> lenses;

  bool get canSwitchLens => lenses.length > 1 && phase is Framing;

  ShotState copyWith({
    CameraOptions? options,
    ShotPhase? phase,
    List<CameraLens>? lenses,
  }) =>
      ShotState(
        options: options ?? this.options,
        phase: phase ?? this.phase,
        lenses: lenses ?? this.lenses,
      );
}

/// Takes the next photo for [albumId]: framing against the last one,
/// an optional countdown, then keep or retake.
class ShotController extends Notifier<ShotState> {
  ShotController(this.albumId);

  final int albumId;
  Timer? _countdown;

  /// The shot under review, kept outside [state] so disposal can clean up
  /// without reading it.
  File? _unkept;

  CameraSession get _camera => ref.read(CameraDeps.session);

  @override
  ShotState build() {
    // Watching keeps the camera open for as long as this screen needs it.
    ref.watch(CameraDeps.session);
    ref.onDispose(() {
      _countdown?.cancel();
      // A shot nobody kept is a temporary file; don't leave it behind.
      if (_unkept case final shot?) _deleteQuietly(shot);
    });
    Future.microtask(() => _start(const CameraOptions().lens));
    return const ShotState();
  }

  Future<void> _start(CameraLens lens) async {
    state = state.copyWith(phase: const Starting());
    try {
      await _camera.start(lens);
      if (!ref.mounted) return;
      state = state.copyWith(
        lenses: _camera.lenses,
        options: state.options.copyWith(lens: lens),
        phase: const Framing(),
      );
    } on CameraUnavailable catch (error) {
      if (ref.mounted) state = state.copyWith(phase: Unavailable(error.problem));
    }
  }

  Future<void> switchLens() async {
    if (!state.canSwitchLens) return;
    final lenses = state.lenses;
    final next = lenses[(lenses.indexOf(state.options.lens) + 1) % lenses.length];
    await _start(next);
  }

  void setGhostOpacity(double opacity) => state = state.copyWith(
        options: state.options.copyWith(ghostOpacity: opacity.clamp(0, 1)),
      );

  void cycleGrid() => state = state.copyWith(
        options: state.options.copyWith(grid: state.options.grid.next),
      );

  void cycleTimer() => state = state.copyWith(
        options: state.options.copyWith(timer: state.options.timer.next),
      );

  /// The shutter: takes the photo, starts the countdown, or cancels a
  /// countdown already running.
  void shoot() {
    switch (state.phase) {
      case CountingDown():
        _countdown?.cancel();
        state = state.copyWith(phase: const Framing());
      case Framing():
        final seconds = state.options.timer.delay.inSeconds;
        if (seconds == 0) {
          _capture();
          return;
        }
        state = state.copyWith(phase: CountingDown(seconds));
        _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
          final left = (state.phase as CountingDown).secondsLeft - 1;
          if (left > 0) {
            state = state.copyWith(phase: CountingDown(left));
          } else {
            timer.cancel();
            _capture();
          }
        });
      default:
        return;
    }
  }

  Future<void> _capture() async {
    state = state.copyWith(phase: const Capturing());
    try {
      final shot = await _camera.takePicture();
      if (!ref.mounted) {
        _deleteQuietly(shot);
        return;
      }
      _unkept = shot;
      state = state.copyWith(phase: Reviewing(shot));
    } on CameraUnavailable {
      if (ref.mounted) {
        state = state.copyWith(phase: const Framing(lastShotFailed: true));
      }
    }
  }

  void retake() {
    if (state.phase case Reviewing(:final shot)) {
      _deleteQuietly(shot);
      _unkept = null;
      state = state.copyWith(phase: const Framing());
    }
  }

  /// Stores the reviewed shot at the end of the album's timeline.
  Future<void> keep() async {
    final phase = state.phase;
    if (phase is! Reviewing) return;
    state = state.copyWith(phase: const Saving());
    try {
      final photo = await ref
          .read(DataDeps.photoRepository)
          .addFromFile(phase.shot, albumId: albumId);
      _deleteQuietly(phase.shot);
      _unkept = null;
      if (ref.mounted) state = state.copyWith(phase: Saved(photo));
    } catch (_) {
      // Keep the shot on screen so nothing is lost; saving can be retried.
      if (ref.mounted) state = state.copyWith(phase: phase);
      rethrow;
    }
  }

  static void _deleteQuietly(File file) {
    file.delete().ignore();
  }
}
