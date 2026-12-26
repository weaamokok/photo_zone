import 'package:flutter/material.dart';

import '../camera_options.dart';

/// The grid lines for [guide], drawn over the preview.
class FramingGuides extends StatelessWidget {
  const FramingGuides({super.key, required this.guide});

  final GridGuide guide;

  @override
  Widget build(BuildContext context) => switch (guide) {
        GridGuide.off => const SizedBox.expand(),
        GridGuide.thirds => const CustomPaint(
            size: Size.infinite,
            painter: _ThirdsPainter(),
          ),
      };
}

class _ThirdsPainter extends CustomPainter {
  const _ThirdsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .55)
      ..strokeWidth = 1;
    for (final f in const [1 / 3, 2 / 3]) {
      canvas
        ..drawLine(Offset(size.width * f, 0), Offset(size.width * f, size.height), paint)
        ..drawLine(Offset(0, size.height * f), Offset(size.width, size.height * f), paint);
    }
  }

  @override
  bool shouldRepaint(_ThirdsPainter oldDelegate) => false;
}
