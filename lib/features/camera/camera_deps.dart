import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'camera_session.dart';
import 'device_camera_session.dart';
import 'shot_controller.dart';

abstract final class CameraDeps {
  /// The live camera, released when the camera screen closes.
  static final session = Provider.autoDispose<CameraSession>(
    (ref) {
      final session = DeviceCameraSession();
      ref.onDispose(session.dispose);
      return session;
    },
    name: 'cameraSession',
  );

  static final shot =
      NotifierProvider.autoDispose.family<ShotController, ShotState, int>(
    ShotController.new,
    name: 'shot',
  );
}
