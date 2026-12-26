import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/format/dates.dart';
import '../../../core/widgets/photo_image.dart';
import '../../../domain/domain.dart';

/// One photo of the timelapse in a 3:4 frame, the same shape the camera
/// takes, with how far in it is stamped on it.
class TimelapseFrame extends StatelessWidget {
  const TimelapseFrame({
    super.key,
    required this.photo,
    required this.image,
    required this.stamp,
    required this.transition,
    required this.position,
  });

  final ProgressPhoto photo;
  final ImageProvider image;

  /// "Week 6".
  final String stamp;
  final Duration transition;

  /// "Photo 7 of 9", for screen readers.
  final String position;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Semantics(
          image: true,
          label: '$stamp, ${formatDay(photo.takenAt)}, $position',
          excludeSemantics: true,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: Color(0xff161214)),
              AnimatedSwitcher(
                duration: transition,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                layoutBuilder: (current, previous) => Stack(
                  fit: StackFit.expand,
                  children: [...previous, ?current],
                ),
                child: Image(
                  key: ValueKey(photo.id),
                  image: image,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (context, error, stackTrace) =>
                      const MissingPhoto(),
                ),
              ),
              PositionedDirectional(
                start: 12,
                bottom: 12,
                child: _Stamp(stamp: stamp, date: photo.takenAt),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The decoded size every frame shares, so a photo loaded ahead is the
  /// one shown: the screen's width in pixels, which the frame never exceeds.
  static ImageProvider imageFor(BuildContext context, File file) {
    final width = MediaQuery.sizeOf(context).width *
        MediaQuery.devicePixelRatioOf(context);
    return ResizeImage.resizeIfNeeded(width.round(), null, FileImage(file));
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.stamp, required this.date});

  final String stamp;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0x99000000),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              stamp,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                height: 1.1,
              ),
            ),
            Text(
              formatDay(date),
              style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
