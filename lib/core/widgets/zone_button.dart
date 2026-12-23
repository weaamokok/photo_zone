import 'package:flutter/material.dart';

/// The app's wide pill button with the offset outline.
class ZoneButton extends StatelessWidget {
  const ZoneButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onTap != null && !isLoading;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Container(
        height: 50,
        padding: const EdgeInsets.fromLTRB(1, 1, 1, 5),
        decoration: BoxDecoration(
          border: Border.all(color: scheme.onSurface),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Material(
          color: enabled
              ? scheme.primaryContainer
              : scheme.primaryContainer.withValues(alpha: .5),
          borderRadius: BorderRadius.circular(25),
          child: InkWell(
            borderRadius: BorderRadius.circular(25),
            onTap: enabled ? onTap : null,
            child: Center(
              child: isLoading
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                    )
                  : Text(
                      label,
                      style: TextStyle(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
