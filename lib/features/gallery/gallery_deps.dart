import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/domain.dart';
import 'selection_controller.dart';

abstract final class GalleryDeps {
  static final selection = NotifierProvider.autoDispose
      .family<SelectionController, Set<int>, PhotoScope>(
    SelectionController.new,
    name: 'gallerySelection',
  );
}
