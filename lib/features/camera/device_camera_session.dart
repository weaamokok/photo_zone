import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'camera_options.dart';
import 'camera_session.dart';

/// The phone's own cameras, through the camera plugin.
class DeviceCameraSession implements CameraSession {
  List<CameraDescription> _cameras = const [];
  CameraController? _controller;

  @override
  List<CameraLens> get lenses => [
        for (final lens in CameraLens.values)
          if (_cameras.any((c) => c.lensDirection == _direction(lens))) lens,
      ];

  @override
  Future<void> start(CameraLens lens) async {
    try {
      if (_cameras.isEmpty) _cameras = await availableCameras();
      final camera = _cameras.where((c) => c.lensDirection == _direction(lens));
      final description = camera.isNotEmpty ? camera.first : _cameras.firstOrNull;
      if (description == null) throw const CameraUnavailable(CameraProblem.noCamera);

      await _controller?.dispose();
      final controller = CameraController(
        description,
        // The full sensor keeps the 3:4 frame the timeline is shown in.
        ResolutionPreset.max,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      _controller = controller;
      await controller.initialize();
    } on CameraException catch (error) {
      throw CameraUnavailable(_problemFor(error.code));
    } on PlatformException catch (error) {
      throw CameraUnavailable(_problemFor(error.code));
    }
  }

  @override
  Widget preview() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const ColoredBox(color: Colors.black);
    }
    // The plugin reports the landscape ratio; the screen is portrait.
    final size = controller.value.previewSize!;
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: size.shortestSide,
        height: size.longestSide,
        child: CameraPreview(controller),
      ),
    );
  }

  @override
  Future<File> takePicture() async {
    final controller = _controller;
    if (controller == null) throw const CameraUnavailable(CameraProblem.failed);
    try {
      final shot = await controller.takePicture();
      return File(shot.path);
    } on CameraException {
      throw const CameraUnavailable(CameraProblem.failed);
    }
  }

  @override
  Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
  }

  static CameraLensDirection _direction(CameraLens lens) => switch (lens) {
        CameraLens.back => CameraLensDirection.back,
        CameraLens.front => CameraLensDirection.front,
      };

  static CameraProblem _problemFor(String code) =>
      code.toLowerCase().contains('denied') ||
              code.toLowerCase().contains('restricted')
          ? CameraProblem.accessDenied
          : CameraProblem.failed;
}
