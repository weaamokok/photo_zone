import 'dart:io';

import 'package:flutter/widgets.dart';

import 'camera_options.dart';

/// Why the camera can't be used.
enum CameraProblem { noCamera, accessDenied, failed }

class CameraUnavailable implements Exception {
  const CameraUnavailable(this.problem);

  final CameraProblem problem;

  @override
  String toString() => 'CameraUnavailable(${problem.name})';
}

/// A live camera. The device implementation wraps the camera plugin; tests
/// and the simulator use stand-ins, so the screen never talks to a plugin.
abstract class CameraSession {
  /// The lenses this device has, never empty once [start] succeeded.
  List<CameraLens> get lenses;

  /// Starts showing [lens]. Throws [CameraUnavailable].
  Future<void> start(CameraLens lens);

  /// The live image, filling whatever box it is given in portrait.
  Widget preview();

  /// A temporary file the caller owns and deletes once stored.
  Future<File> takePicture();

  Future<void> dispose();
}
