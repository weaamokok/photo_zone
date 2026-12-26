import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/widgets.dart';

/// How fast the photos go by.
enum PlaybackSpeed {
  slow('0.5×', 2),
  normal('1×', 1),
  fast('2×', .5);

  const PlaybackSpeed(this.label, this._scale);

  final String label;
  final double _scale;

  /// How long each photo shows at 1×.
  static const baseFrame = Duration(milliseconds: 700);

  Duration get frame => baseFrame * _scale;

  /// The latest photo stays up longer, so the loop lands on where you are now.
  Duration get hold => frame * 3;

  PlaybackSpeed get next => values[(index + 1) % values.length];
}

/// How one photo gives way to the next.
enum FrameTransition {
  cut('Cut', EneftyIcons.scissor_outline),
  fade('Fade', EneftyIcons.blend_2_outline);

  const FrameTransition(this.label, this.icon);

  final String label;
  final IconData icon;

  /// A fade takes most of a frame but leaves the photo a moment to settle.
  Duration duration(PlaybackSpeed speed) => switch (this) {
        cut => Duration.zero,
        fade => speed.frame * .6,
      };

  FrameTransition get next => values[(index + 1) % values.length];
}
