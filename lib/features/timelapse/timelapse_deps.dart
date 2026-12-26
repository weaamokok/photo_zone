import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/domain.dart';
import 'timelapse_controller.dart';

abstract final class TimelapseDeps {
  static final player = NotifierProvider.autoDispose
      .family<TimelapseController, TimelapseState, PhotoScope>(
    TimelapseController.new,
    name: 'timelapsePlayer',
  );
}
