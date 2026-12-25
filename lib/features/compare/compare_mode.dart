import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/widgets.dart';

import 'compare_pair.dart';
import 'views/side_by_side_view.dart';
import 'views/slider_view.dart';

/// The ways to look at two photos. A new way is a view in `views/` and one
/// value here.
enum CompareMode {
  sideBySide('Side by side', EneftyIcons.row_horizontal_outline, SideBySideView.new),
  slider('Slider', EneftyIcons.arrow_swap_horizontal_outline, SliderView.new);

  const CompareMode(this.label, this.icon, this.view);

  final String label;
  final IconData icon;
  final Widget Function({Key? key, required ComparePair pair}) view;
}

/// Which side of the comparison the next photo tapped in the timeline
/// replaces.
enum CompareSide {
  before('Before'),
  after('After');

  const CompareSide(this.label);

  final String label;
}
