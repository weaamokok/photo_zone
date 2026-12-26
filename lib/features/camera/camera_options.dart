import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/widgets.dart';

/// Which way the camera faces.
enum CameraLens {
  back('Back camera'),
  front('Front camera');

  const CameraLens(this.label);

  final String label;

  /// Previews of the front camera are mirrored like a mirror, but the saved
  /// photo is not, so a past photo is flipped to line up with the preview.
  bool get previewMirrored => this == front;
}

/// Lines drawn over the preview to help frame the same way each time.
/// Add a guide by adding a value and painting it in `FramingGuides`.
enum GridGuide {
  off('No grid', EneftyIcons.grid_1_outline),
  thirds('Thirds', EneftyIcons.grid_8_outline);

  const GridGuide(this.label, this.icon);

  final String label;
  final IconData icon;

  GridGuide get next => values[(index + 1) % values.length];
}

/// A delay before the photo is taken, so you can get into the same pose.
enum ShotTimer {
  off(Duration.zero, 'No timer'),
  three(Duration(seconds: 3), '3 s'),
  ten(Duration(seconds: 10), '10 s');

  const ShotTimer(this.delay, this.label);

  final Duration delay;
  final String label;

  ShotTimer get next => values[(index + 1) % values.length];
}

/// How the camera is set up for this album's next photo.
class CameraOptions {
  const CameraOptions({
    this.lens = CameraLens.back,
    this.ghostOpacity = defaultGhostOpacity,
    this.grid = GridGuide.off,
    this.timer = ShotTimer.off,
  });

  /// Strong enough to line up against, faint enough to see yourself.
  static const defaultGhostOpacity = .35;

  final CameraLens lens;

  /// How visible the album's last photo is over the preview; 0 hides it.
  final double ghostOpacity;
  final GridGuide grid;
  final ShotTimer timer;

  CameraOptions copyWith({
    CameraLens? lens,
    double? ghostOpacity,
    GridGuide? grid,
    ShotTimer? timer,
  }) =>
      CameraOptions(
        lens: lens ?? this.lens,
        ghostOpacity: ghostOpacity ?? this.ghostOpacity,
        grid: grid ?? this.grid,
        timer: timer ?? this.timer,
      );
}
