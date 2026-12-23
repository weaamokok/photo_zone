import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_zone_app/data/data_deps.dart';
import 'package:photo_zone_app/domain/domain.dart';
import 'package:photo_zone_app/features/capture/capture_deps.dart';
import 'package:photo_zone_app/features/capture/photo_source.dart';

import '../support/test_env.dart';

/// Returns a prepared file, or null to act like a cancelled picker.
class FakePhotoSource extends PhotoSource {
  FakePhotoSource(this.next) : super(ImagePicker());

  File? next;
  final requested = <CaptureSource>[];

  @override
  Future<File?> pick(CaptureSource source) async {
    requested.add(source);
    return next;
  }
}

void main() {
  late TestEnv env;

  setUp(() async => env = await TestEnv.create());

  group('CaptureController', () {
    test('stores a captured photo in the given album', () async {
      final source = FakePhotoSource(await env.tempPhoto());
      final container = env.container(
        extra: [CaptureDeps.photoSource.overrideWithValue(source)],
      );
      final album = await container
          .read(DataDeps.albumRepository)
          .create(name: 'Skin', color: 1);

      final photo = await container
          .read(CaptureDeps.captureController)
          .capture(CaptureSource.camera, albumId: album.id);

      expect(source.requested, [CaptureSource.camera]);
      expect(photo!.albumId, album.id);
      expect(
        container.read(DataDeps.photoRepository).fileFor(photo).existsSync(),
        isTrue,
      );
    });

    test('returns null and stores nothing when cancelled', () async {
      final container = env.container(
        extra: [CaptureDeps.photoSource.overrideWithValue(FakePhotoSource(null))],
      );

      final photo = await container
          .read(CaptureDeps.captureController)
          .capture(CaptureSource.library);

      expect(photo, isNull);
      expect(
        await container
            .read(DataDeps.photoRepository)
            .watchPhotos(PhotoScope.all)
            .first,
        isEmpty,
      );
    });
  });

  group('FilePhotoController', () {
    test('files the photo with a new date and note', () async {
      final container = env.container();
      final photos = container.read(DataDeps.photoRepository);
      final album = await container
          .read(DataDeps.albumRepository)
          .create(name: 'Garden', color: 1);
      final photo = await photos.addFromFile(await env.tempPhoto());
      final provider = CaptureDeps.filePhoto(photo);
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);
      final takenAt = DateTime(2026, 6, 1, 9);

      container.read(provider.notifier)
        ..toggleAlbum(album.id)
        ..setTakenAt(takenAt);
      final filedInto =
          await container.read(provider.notifier).save(note: ' first bloom ');

      final saved = await photos.watchPhoto(photo.id).first;
      expect(filedInto, album.id);
      expect(saved!.albumId, album.id);
      expect(saved.takenAt, takenAt);
      expect(saved.note, 'first bloom');
    });

    test('toggling the selected album again leaves the photo unsorted',
        () async {
      final container = env.container();
      final photo = await container
          .read(DataDeps.photoRepository)
          .addFromFile(await env.tempPhoto());
      final provider = CaptureDeps.filePhoto(photo);
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);

      container.read(provider.notifier)
        ..toggleAlbum(7)
        ..toggleAlbum(7);

      expect(container.read(provider).albumId, isNull);
      expect(await container.read(provider.notifier).save(note: ''), isNull);
    });
  });
}
