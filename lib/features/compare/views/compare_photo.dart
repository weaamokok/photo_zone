import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/dates.dart';
import '../../../core/widgets/photo_image.dart';
import '../../../data/data_deps.dart';
import '../../../domain/domain.dart';
import '../compare_mode.dart';

/// One side of a comparison: the photo filling its box, labelled with its
/// side and date. Every view uses it, so both photos are always cropped
/// the same way and line up.
class ComparePhoto extends ConsumerWidget {
  const ComparePhoto({
    super.key,
    required this.photo,
    required this.side,
    this.labelAlignment = AlignmentDirectional.topStart,
  });

  final ProgressPhoto photo;
  final CompareSide side;
  final AlignmentGeometry labelAlignment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      fit: StackFit.expand,
      children: [
        PhotoImage(file: ref.watch(DataDeps.photoRepository).fileFor(photo)),
        Align(
          alignment: labelAlignment,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: CompareLabel(
              text: '${side.label} · ${formatShortDay(photo.takenAt)}',
            ),
          ),
        ),
      ],
    );
  }
}

class CompareLabel extends StatelessWidget {
  const CompareLabel({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
