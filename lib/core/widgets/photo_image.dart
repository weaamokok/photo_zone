import 'dart:io';

import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';

/// A stored photo, with a placeholder when its file is missing or unreadable.
class PhotoImage extends StatelessWidget {
  const PhotoImage({
    super.key,
    required this.file,
    this.fit = BoxFit.cover,
    this.decodeWidth,
  });

  final File file;
  final BoxFit fit;

  /// Logical width to decode at; set it for thumbnails to save memory.
  final double? decodeWidth;

  @override
  Widget build(BuildContext context) {
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return Image.file(
      file,
      fit: fit,
      gaplessPlayback: true,
      cacheWidth: decodeWidth == null ? null : (decodeWidth! * pixelRatio).round(),
      errorBuilder: (context, error, stackTrace) => const MissingPhoto(),
    );
  }
}

class MissingPhoto extends StatelessWidget {
  const MissingPhoto({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          EneftyIcons.gallery_slash_outline,
          color: scheme.onSurfaceVariant,
          semanticLabel: 'Photo not found',
        ),
      ),
    );
  }
}
