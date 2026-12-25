import 'package:flutter/material.dart';

import '../compare_mode.dart';
import '../compare_pair.dart';
import 'compare_photo.dart';

/// One photo over the other, with a handle that reveals the change across
/// the same spot.
class SliderView extends StatefulWidget {
  const SliderView({super.key, required this.pair});

  final ComparePair pair;

  @override
  State<SliderView> createState() => _SliderViewState();
}

class _SliderViewState extends State<SliderView> {
  static const _step = .1;

  /// How much of the width shows the before photo.
  double _split = .5;

  void _moveTo(double split) => setState(() => _split = split.clamp(0, 1));

  @override
  Widget build(BuildContext context) {
    final pair = widget.pair;
    final percent = (_split * 100).round();

    return Center(
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return Semantics(
              slider: true,
              label: 'Before and after',
              value: '$percent% before',
              increasedValue: '${((_split + _step).clamp(0, 1) * 100).round()}% before',
              decreasedValue: '${((_split - _step).clamp(0, 1) * 100).round()}% before',
              onIncrease: () => _moveTo(_split + _step),
              onDecrease: () => _moveTo(_split - _step),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (details) => _moveTo(details.localPosition.dx / width),
                onHorizontalDragUpdate: (details) =>
                    _moveTo(details.localPosition.dx / width),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ComparePhoto(
                      photo: pair.after,
                      side: CompareSide.after,
                      labelAlignment: Alignment.topRight,
                    ),
                    ClipRect(
                      clipper: _LeftPart(_split),
                      child: ComparePhoto(
                        photo: pair.before,
                        side: CompareSide.before,
                        labelAlignment: Alignment.topLeft,
                      ),
                    ),
                    Positioned(
                      left: _split * width - 1,
                      top: 0,
                      bottom: 0,
                      width: 2,
                      child: const ColoredBox(color: Colors.white),
                    ),
                    Positioned(
                      left: _split * width - 20,
                      top: 0,
                      bottom: 0,
                      width: 40,
                      child: const Center(child: _Handle()),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LeftPart extends CustomClipper<Rect> {
  const _LeftPart(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(_LeftPart oldClipper) => oldClipper.fraction != fraction;
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(blurRadius: 6, color: Colors.black26)],
      ),
      child: Padding(
        padding: EdgeInsets.all(8),
        child: Icon(Icons.compare_arrows, size: 20, color: Colors.black87),
      ),
    );
  }
}
