import 'package:flutter/material.dart';

import '../compare_mode.dart';
import '../compare_pair.dart';
import 'compare_photo.dart';

/// Both photos next to each other, at the same size.
class SideBySideView extends StatelessWidget {
  const SideBySideView({super.key, required this.pair});

  final ComparePair pair;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: 2 * 3 / 4,
        child: Row(
          children: [
            Expanded(
              child: ComparePhoto(photo: pair.before, side: CompareSide.before),
            ),
            const SizedBox(width: 2),
            Expanded(
              child: ComparePhoto(photo: pair.after, side: CompareSide.after),
            ),
          ],
        ),
      ),
    );
  }
}
