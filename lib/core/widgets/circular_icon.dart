import 'package:flutter/material.dart';

/// The app's round, outlined icon button.
class CircularIcon extends StatelessWidget {
  const CircularIcon({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.size = 45,
    this.color,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String tooltip;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.onSurface;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: outline),
      ),
      child: CircleAvatar(
        backgroundColor: color,
        child: IconButton(
          icon: Icon(icon),
          tooltip: tooltip,
          onPressed: onTap,
        ),
      ),
    );
  }
}
