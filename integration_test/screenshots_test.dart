// The README and store screenshots, from seeded albums with drawn photos
// (a growing plant, rising sourdough, hair growing out), so no real
// person's photos are ever used.
//
//     flutter drive --driver=test_driver/integration_test.dart \
//       --target=integration_test/screenshots_test.dart -d <iOS simulator>
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:photo_zone_app/app/app.dart';
import 'package:photo_zone_app/core/core_deps.dart';
import 'package:photo_zone_app/core/database/app_database.dart';
import 'package:photo_zone_app/data/data_deps.dart';
import 'package:photo_zone_app/domain/domain.dart';
import 'package:photo_zone_app/features/camera/camera_deps.dart';
import 'package:photo_zone_app/features/camera/camera_options.dart';
import 'package:photo_zone_app/features/camera/camera_session.dart';
import 'package:photo_zone_app/features/compare/views/slider_view.dart';

/// What a seeded album shows, drawn at a point of its progress (0 to 1).
enum Subject { plant, sourdough, hair }

void paintSubject(Canvas canvas, Size size, Subject subject, double progress,
    {Offset shift = Offset.zero}) {
  final w = size.width;
  final h = size.height;
  final rect = Offset.zero & size;
  final wall = switch (subject) {
    Subject.plant => const [Color(0xffEEF1E8), Color(0xffD4DCCB)],
    Subject.sourdough => const [Color(0xffF6EDE3), Color(0xffE2D2C0)],
    Subject.hair => const [Color(0xffE9E6F2), Color(0xffCFCADF)],
  };
  canvas.drawRect(
    rect,
    Paint()..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter, wall),
  );
  canvas.save();
  canvas.translate(shift.dx * w, shift.dy * h);
  switch (subject) {
    case Subject.plant:
      // Pot, then a stem that grows and gains leaves.
      final pot = Paint()..color = const Color(0xffC8775A);
      canvas.drawPath(
        Path()
          ..moveTo(w * .32, h * .74)
          ..lineTo(w * .68, h * .74)
          ..lineTo(w * .62, h * .94)
          ..lineTo(w * .38, h * .94)
          ..close(),
        pot,
      );
      canvas.drawRect(Rect.fromLTWH(w * .29, h * .71, w * .42, h * .04), pot);
      final top = h * (.68 - .5 * progress);
      final stem = Paint()
        ..color = const Color(0xff4E7A44)
        ..strokeWidth = w * .02
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(w * .5, h * .71), Offset(w * .5, top), stem);
      final leaf = Paint()..color = const Color(0xff5E9A52);
      final leaves = 2 + (progress * 7).round();
      for (var i = 0; i < leaves; i++) {
        final y = h * .69 - (h * .69 - top) * (i + 1) / (leaves + .5);
        final side = i.isEven ? 1 : -1;
        final len = w * (.09 + .13 * progress) * (1 - i / (leaves * 1.6));
        canvas.save();
        canvas.translate(w * .5, y);
        canvas.rotate(side * -.5);
        canvas.drawOval(
          Rect.fromLTWH(side > 0 ? 0 : -len, -len * .28, len, len * .56),
          leaf,
        );
        canvas.restore();
      }
    case Subject.sourdough:
      // A jar with a band marking the start, and dough that rises past it.
      final glass = Paint()..color = const Color(0x55FFFFFF);
      final jar = RRect.fromLTRBR(w * .28, h * .28, w * .72, h * .9, Radius.circular(w * .06));
      final dough = Paint()..color = const Color(0xffF3E2C4);
      final level = h * (.78 - .38 * progress);
      canvas
        ..save()
        ..clipRRect(jar)
        ..drawRect(Rect.fromLTRB(w * .28, level, w * .72, h * .9), dough)
        ..restore()
        ..drawRRect(jar, glass)
        ..drawRRect(
          jar,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * .012
            ..color = const Color(0xff9C8B78),
        )
        ..drawLine(
          Offset(w * .28, h * .78),
          Offset(w * .72, h * .78),
          Paint()
            ..color = const Color(0xffC8775A)
            ..strokeWidth = w * .015,
        )
        ..drawRect(
          Rect.fromLTRB(w * .26, h * .24, w * .74, h * .29),
          Paint()..color = const Color(0xff7A6A5A),
        );
    case Subject.hair:
      // A head and shoulders, with hair that grows longer.
      final skin = Paint()..color = const Color(0xffC99A82);
      final hair = Paint()..color = const Color(0xff3B2A24);
      final shirt = Paint()..color = const Color(0xff6F7FA8);
      final cx = w * .5;
      final length = h * (.06 + .3 * progress);
      canvas.drawRRect(
        RRect.fromLTRBR(cx - w * .26, h * .17, cx + w * .26, h * .42 + length,
            Radius.circular(w * .2)),
        hair,
      );
      canvas.drawRRect(
        RRect.fromLTRBR(w * .14, h * .7, w * .86, h * 1.05, Radius.circular(w * .2)),
        shirt,
      );
      canvas.drawRect(Rect.fromLTRB(cx - w * .07, h * .52, cx + w * .07, h * .7), skin);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, h * .4), width: w * .36, height: h * .3),
        skin,
      );
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, h * .3), width: w * .42, height: h * .2),
        math.pi,
        math.pi,
        true,
        hair,
      );
  }
  canvas.restore();
}

Future<File> drawPhoto(Directory dir, Subject subject, double progress, int n) async {
  const size = Size(600, 800);
  final recorder = ui.PictureRecorder();
  paintSubject(Canvas(recorder), size, subject, progress);
  final image = await recorder
      .endRecording()
      .toImage(size.width.toInt(), size.height.toInt());
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File('${dir.path}/${subject.name}_$n.png');
  await file.writeAsBytes(png!.buffer.asUint8List());
  return file;
}

/// The camera showing the plant a little further on and a little off from
/// the last photo, so the overlay has something to line up.
class SeededCamera implements CameraSession {
  @override
  List<CameraLens> get lenses => CameraLens.values;

  @override
  Future<void> start(CameraLens lens) async {}

  @override
  Widget preview() => CustomPaint(
        size: Size.infinite,
        painter: _SubjectPainter(Subject.plant, 1.08, const Offset(.06, -.02)),
      );

  @override
  Future<File> takePicture() => throw UnimplementedError();

  @override
  Future<void> dispose() async {}
}

class _SubjectPainter extends CustomPainter {
  const _SubjectPainter(this.subject, this.progress, this.shift);

  final Subject subject;
  final double progress;
  final Offset shift;

  @override
  void paint(Canvas canvas, Size size) =>
      paintSubject(canvas, size, subject, progress, shift: shift);

  @override
  bool shouldRepaint(_SubjectPainter old) => false;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 11, 20, 10);

  testWidgets('screenshots', (tester) async {
    final temp = await Directory.systemTemp.createTemp('screens');
    final drawn = await Directory('${temp.path}/drawn').create();
    final db = AppDatabase(NativeDatabase.memory());
    final container = ProviderContainer(overrides: [
      CoreDeps.database.overrideWithValue(db),
      CoreDeps.photosDirectory.overrideWithValue(Directory('${temp.path}/photos')),
      CoreDeps.clock.overrideWithValue(() => now),
      CameraDeps.session.overrideWith((ref) => SeededCamera()),
    ]);
    final albums = container.read(DataDeps.albumRepository);
    final photos = container.read(DataDeps.photoRepository);

    // Oldest album first, so the plant, created last, leads the home screen.
    Future<void> seed(String name, int color, ReminderCadence reminder,
        Subject subject, int count, Duration every, {Map<int, String> notes = const {}}) async {
      final album = await albums.create(name: name, color: color, reminder: reminder);
      for (var i = 0; i < count; i++) {
        final photo = await photos.addFromFile(
          await drawPhoto(drawn, subject, i / (count - 1), i),
          albumId: album.id,
          takenAt: now.subtract(every * (count - 1 - i)),
        );
        if (notes[i] case final note?) await photos.setNote(photo.id, note);
      }
    }

    await seed('Hair growth', AlbumPalette.colors[3].value, ReminderCadence.monthly,
        Subject.hair, 6, const Duration(days: 30));
    await seed('Sourdough', AlbumPalette.colors[5].value, ReminderCadence.daily,
        Subject.sourdough, 6, const Duration(hours: 20));
    await seed('Monstera', AlbumPalette.colors[2].value, ReminderCadence.weekly,
        Subject.plant, 9, const Duration(days: 7),
        notes: {8: 'New leaf unfurled this week. Moved it closer to the window.'});

    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      await binding.takeScreenshot(name);
    }

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const PhotoZoneApp(),
    ));
    await tester.pumpAndSettle();
    await shot('1_albums');

    await tester.tap(find.bySemanticsLabel(RegExp('^Monstera')));
    await tester.pumpAndSettle();
    await shot('2_album');

    await tester.tap(find.byTooltip('Play your progress'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await shot('3a_timelapse_playing');
    await tester.tap(find.bySemanticsLabel('Pause'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Slider), const Offset(400, 0));
    await tester.pumpAndSettle();
    await shot('3b_timelapse_paused');
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Compare'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Slider'));
    await tester.pumpAndSettle();
    // Just past the stem, so the seedling shows beside the grown plant.
    await tester.drag(find.byType(SliderView), const Offset(36, 0));
    await shot('3_compare');
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel(RegExp('Photo from')).first);
    await tester.pumpAndSettle();
    await shot('4_viewer');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add a progress photo').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take a photo').last);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('No grid'));
    await shot('5_camera');
    await tester.tap(find.byTooltip('Close camera'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    binding.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await shot('6_albums_dark');
    binding.platformDispatcher.clearPlatformBrightnessTestValue();

    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await db.close();
    await temp.delete(recursive: true);
  });
}
