import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/data_deps.dart';
import '../../domain/domain.dart';
import 'capture_controller.dart';
import 'file_photo_controller.dart';
import 'photo_source.dart';

abstract final class CaptureDeps {
  static final photoSource = Provider<PhotoSource>(
    (ref) => PhotoSource(ImagePicker()),
    name: 'photoSource',
  );

  static final captureController = Provider<CaptureController>(
    (ref) => CaptureController(
      source: ref.watch(photoSource),
      photos: ref.watch(DataDeps.photoRepository),
    ),
    name: 'captureController',
  );

  /// The details being edited for one photo on the "file it" screen.
  static final filePhoto = NotifierProvider.autoDispose
      .family<FilePhotoController, FilePhotoDraft, ProgressPhoto>(
    FilePhotoController.new,
    name: 'filePhoto',
  );
}
