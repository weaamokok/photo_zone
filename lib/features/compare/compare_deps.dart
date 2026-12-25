import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'compare_controller.dart';

abstract final class CompareDeps {
  static final compare = NotifierProvider.autoDispose
      .family<CompareController, CompareState, CompareRequest>(
    CompareController.new,
    name: 'compare',
  );
}
