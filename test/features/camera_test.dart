import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_zone_app/data/data_deps.dart';
import 'package:photo_zone_app/domain/domain.dart';
import 'package:photo_zone_app/features/camera/camera_deps.dart';
import 'package:photo_zone_app/features/camera/camera_options.dart';
import 'package:photo_zone_app/features/camera/camera_session.dart';
import 'package:photo_zone_app/features/camera/shot_controller.dart';

import '../support/test_env.dart';

class FakeCamera implements CameraSession {
  FakeCamera(this.dir, {this.problem, this.available = CameraLens.values});

  final Directory dir;
  final CameraProblem? problem;
  final List<CameraLens> available;
  final started = <CameraLens>[];
  final shots = <File>[];

  @override
  List<CameraLens> get lenses => available;

  @override
  Future<void> start(CameraLens lens) async {
    if (problem case final problem?) throw CameraUnavailable(problem);
    started.add(lens);
  }

  @override
  Widget preview() => const SizedBox();

  @override
  Future<File> takePicture() async {
    final file = File('${dir.path}/shot_${shots.length}.jpg');
    shots.add(file);
    await file.create(recursive: true);
    await file.writeAsBytes([0xff, 0xd8, 0xff, 0xd9]);
    return file;
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  late TestEnv env;
  late int albumId;

  setUp(() async {
    env = await TestEnv.create();
    final album = await env
        .container()
        .read(DataDeps.albumRepository)
        .create(name: 'Skin', color: AlbumPalette.defaultColor);
    albumId = album.id;
  });

  ({ProviderContainer container, FakeCamera camera}) open({
    CameraProblem? problem,
    List<CameraLens> lenses = CameraLens.values,
  }) {
    final camera = FakeCamera(
      Directory('${env.tempDir.path}/camera'),
      problem: problem,
      available: lenses,
    );
    final container = env.container(
      extra: [CameraDeps.session.overrideWithValue(camera)],
    );
    final sub = container.listen(CameraDeps.shot(albumId), (_, _) {});
    addTearDown(sub.close);
    return (container: container, camera: camera);
  }

  /// The fake camera writes a real file, so wait for the phase rather than
  /// a fixed number of event-loop turns.
  Future<void> until(ProviderContainer c, bool Function(ShotPhase) done) async {
    for (var i = 0; i < 100 && !done(c.read(CameraDeps.shot(albumId)).phase); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  ShotState stateOf(ProviderContainer c) => c.read(CameraDeps.shot(albumId));
  ShotController controllerOf(ProviderContainer c) =>
      c.read(CameraDeps.shot(albumId).notifier);

  test('a kept shot goes into the album and its temporary file is removed',
      () async {
    final (:container, :camera) = open();
    await pumpEventQueue();
    expect(stateOf(container).phase, isA<Framing>());

    controllerOf(container).shoot();
    await until(container, (p) => p is Reviewing);
    expect(stateOf(container).phase, isA<Reviewing>());

    await controllerOf(container).keep();

    final saved = stateOf(container).phase as Saved;
    expect(saved.photo.albumId, albumId);
    expect(env.photosDir.listSync(), hasLength(1));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(camera.shots.single.existsSync(), isFalse);
  });

  test('a retake throws the shot away and nothing is stored', () async {
    final (:container, :camera) = open();
    await pumpEventQueue();
    controllerOf(container).shoot();
    await until(container, (p) => p is Reviewing);

    controllerOf(container).retake();
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(stateOf(container).phase, isA<Framing>());
    expect(camera.shots.single.existsSync(), isFalse);
    final photos = await container
        .read(DataDeps.photoRepository)
        .watchPhotos(PhotoScope.album(albumId))
        .first;
    expect(photos, isEmpty);
  });

  test('the timer counts down, then takes the photo', () {
    fakeAsync((async) {
      final (:container, :camera) = open();
      async.flushMicrotasks();
      controllerOf(container)
        ..cycleTimer() // 3 s
        ..shoot();

      expect((stateOf(container).phase as CountingDown).secondsLeft, 3);
      async.elapse(const Duration(seconds: 2));
      expect((stateOf(container).phase as CountingDown).secondsLeft, 1);
      expect(camera.shots, isEmpty);

      async.elapse(const Duration(seconds: 1));
      async.flushMicrotasks();
      expect(camera.shots, hasLength(1));
    });
  });

  test('pressing the shutter during the countdown cancels it', () {
    fakeAsync((async) {
      final (:container, :camera) = open();
      async.flushMicrotasks();
      controllerOf(container)
        ..cycleTimer()
        ..shoot();
      async.elapse(const Duration(seconds: 1));

      controllerOf(container).shoot();
      async.elapse(const Duration(seconds: 5));

      expect(stateOf(container).phase, isA<Framing>());
      expect(camera.shots, isEmpty);
    });
  });

  test('switching lenses cycles through the ones the device has', () async {
    final (:container, :camera) = open();
    await pumpEventQueue();

    await controllerOf(container).switchLens();
    expect(stateOf(container).options.lens, CameraLens.front);
    await controllerOf(container).switchLens();
    expect(camera.started, [CameraLens.back, CameraLens.front, CameraLens.back]);
  });

  test('a device with one lens offers no switch', () async {
    final (:container, camera: _) = open(lenses: [CameraLens.back]);
    await pumpEventQueue();
    expect(stateOf(container).canSwitchLens, isFalse);
  });

  test('denied access is reported, not thrown', () async {
    final (:container, camera: _) = open(problem: CameraProblem.accessDenied);
    await pumpEventQueue();
    expect(
      stateOf(container).phase,
      isA<Unavailable>().having((p) => p.problem, 'problem', CameraProblem.accessDenied),
    );
  });
}
