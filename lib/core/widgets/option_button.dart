import 'package:flutter/material.dart';

/// An icon over a short label, for a row of settings on a dark surface
/// (the camera's grid and timer, the player's speed and transition).
class OptionButton extends StatelessWidget {
  const OptionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// What the button changes, when the label only says its current value.
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = SizedBox(
      width: 88,
      child: TextButton(
        style: TextButton.styleFrom(foregroundColor: Colors.white),
        onPressed: onPressed,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}
