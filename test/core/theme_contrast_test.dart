import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_zone_app/core/theme/app_theme.dart';
import 'package:photo_zone_app/domain/domain.dart';

/// WCAG contrast between two opaque colors.
double contrast(Color a, Color b) {
  final (la, lb) = (a.computeLuminance(), b.computeLuminance());
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + .05) / (lo + .05);
}

const text = 4.5;
const graphic = 3.0;

void main() {
  for (final (name, theme) in [('light', AppTheme.light), ('dark', AppTheme.dark)]) {
    group('$name theme', () {
      final s = theme.colorScheme;

      // Pairs as the app draws them: text on its container, and accents
      // that carry selection or state on the page background.
      final pairs = <String, (Color, Color, double)>{
        'body text': (s.onSurface, s.surface, text),
        'secondary text': (s.onSurfaceVariant, s.surface, text),
        'secondary text on a sheet': (s.onSurfaceVariant, s.surfaceContainerLow, text),
        'text on primary': (s.onPrimary, s.primary, text),
        'buttons': (s.onPrimaryContainer, s.primaryContainer, text),
        'selected segments and chips': (s.onSecondaryContainer, s.secondaryContainer, text),
        'tertiary containers': (s.onTertiaryContainer, s.tertiaryContainer, text),
        'text buttons and focused labels': (s.primary, s.surface, text),
        'selection on a sheet': (s.primary, s.surfaceContainerLow, graphic),
        'borders': (s.outline, s.surface, graphic),
        'errors': (s.onError, s.error, text),
      };

      pairs.forEach((what, pair) {
        final (fg, bg, minimum) = pair;
        test('$what reach $minimum:1', () {
          expect(contrast(fg, bg), greaterThanOrEqualTo(minimum));
        });
      });

      test('the page background is the surface the pairs were checked on', () {
        expect(theme.scaffoldBackgroundColor, s.surface);
      });

      test('folder text is readable on every folder color', () {
        for (final color in AlbumPalette.colors) {
          final fill = FolderColors.fill(color.value, s.brightness);
          expect(
            contrast(FolderColors.ink, fill),
            greaterThanOrEqualTo(text),
            reason: color.name,
          );
        }
      });
    });
  }
}
