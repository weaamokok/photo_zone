import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/photo_image.dart';
import '../../../data/data_deps.dart';
import '../../../domain/domain.dart';
import '../camera_deps.dart';
import '../shot_controller.dart';
import 'framing_guides.dart';

/// The 3:4 frame every timeline photo is shown in: the live camera, the
/// album's last photo faded over it, the guides and the countdown.
class CameraViewfinder extends ConsumerWidget {
  const CameraViewfinder({super.key, required this.state, this.ghost});

  final ShotState state;

  /// The photo to line up against; null for an album's first photo.
  final ProgressPhoto? ghost;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final options = state.options;
    final ghost = this.ghost;
    final phase = state.phase;

    return AspectRatio(
      aspectRatio: 3 / 4,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            switch (phase) {
              Reviewing(:final shot) => Image.file(shot, fit: BoxFit.cover),
              _ => ref.watch(CameraDeps.session).preview(),
            },
            if (ghost != null && phase is! Reviewing && options.ghostOpacity > 0)
              IgnorePointer(
                child: Opacity(
                  opacity: options.ghostOpacity,
                  child: Transform.flip(
                    flipX: options.lens.previewMirrored,
                    child: PhotoImage(
                      file: ref.watch(DataDeps.photoRepository).fileFor(ghost),
                    ),
                  ),
                ),
              ),
            if (phase is! Reviewing) FramingGuides(guide: options.grid),
            if (phase case CountingDown(:final secondsLeft))
              Center(
                child: Text(
                  '$secondsLeft',
                  semanticsLabel: '$secondsLeft seconds',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 120,
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(blurRadius: 16)],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
