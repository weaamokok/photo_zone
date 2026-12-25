import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/dates.dart';
import '../../../core/widgets/photo_image.dart';
import '../../../data/data_deps.dart';
import '../../../domain/domain.dart';

/// A grid cell: the photo, its date, and a check mark while selecting.
class PhotoTile extends ConsumerWidget {
  const PhotoTile({
    super.key,
    required this.photo,
    required this.selecting,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final ProgressPhoto photo;
  final bool selecting;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Photo from ${formatDay(photo.takenAt)}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Stack(
          fit: StackFit.expand,
          children: [
            LayoutBuilder(
              builder: (context, constraints) => PhotoImage(
                file: ref.watch(DataDeps.photoRepository).fileFor(photo),
                decodeWidth: constraints.maxWidth,
              ),
            ),
            PositionedDirectional(
              start: 6,
              bottom: 6,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: Text(
                    formatShortDay(photo.takenAt),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
            ),
            if (selecting) ...[
              if (selected) ColoredBox(color: scheme.surface.withValues(alpha: .45)),
              PositionedDirectional(
                top: 6,
                start: 6,
                child: Icon(
                  selected ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: selected ? scheme.primary : Colors.white,
                  shadows: const [Shadow(blurRadius: 4)],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
