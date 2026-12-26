import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:integration_test/integration_test.dart';
import 'package:photo_zone_app/app/app.dart';
import 'package:photo_zone_app/core/core_deps.dart';
import 'package:photo_zone_app/core/database/app_database.dart';
import 'package:photo_zone_app/features/capture/capture_deps.dart';
import 'package:photo_zone_app/features/camera/camera_deps.dart';
import 'package:photo_zone_app/features/camera/camera_options.dart';
import 'package:photo_zone_app/features/camera/camera_session.dart';
import 'package:photo_zone_app/features/capture/photo_source.dart';
import 'package:photo_zone_app/features/compare/views/slider_view.dart';

/// Stands in for the camera: each pick returns a freshly drawn image in a
/// temporary file, like the real picker does.
class GeneratedPhotoSource extends PhotoSource {
  GeneratedPhotoSource(this.dir) : super(ImagePicker());

  final Directory dir;
  var _count = 0;

  static const _colors = [
    Color(0xffE6A4B4),
    Color(0xffBFD8AF),
    Color(0xffB7C9F2),
    Color(0xffF6D6A8),
  ];

  @override
  Future<File?> pick(CaptureSource source) async {
    final n = _count++;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const size = Size(600, 800);
    canvas.drawRect(Offset.zero & size, Paint()..color = _colors[n % 4]);
    canvas.drawCircle(
      const Offset(300, 400),
      80.0 + n * 40,
      Paint()..color = const Color(0xff282828).withValues(alpha: .6),
    );
    final image = await recorder
        .endRecording()
        .toImage(size.width.toInt(), size.height.toInt());
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('${dir.path}/picker_$n.png');
    await file.writeAsBytes(png!.buffer.asUint8List());
    return file;
  }
}

/// Stands in for the camera plugin, which has no camera on the simulator:
/// the preview is a flat color and each shot is a freshly drawn image.
class GeneratedCamera implements CameraSession {
  GeneratedCamera(this.photos);

  final GeneratedPhotoSource photos;

  @override
  List<CameraLens> get lenses => CameraLens.values;

  @override
  Future<void> start(CameraLens lens) async {}

  @override
  Widget preview() => const ColoredBox(color: Color(0xff8A9A8F));

  @override
  Future<File> takePicture() async =>
      (await photos.pick(CaptureSource.camera))!;

  @override
  Future<void> dispose() async {}
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('track a progress album end to end', (tester) async {
    final temp = await Directory.systemTemp.createTemp('flows');
    final db = AppDatabase(NativeDatabase.memory());
    final photosDir = Directory('${temp.path}/photos');
    final pickerDir = await Directory('${temp.path}/picker').create();
    final source = GeneratedPhotoSource(pickerDir);

    // Screenshots are for reviewing the UI and are taken on iOS only: on the
    // Android emulator, converting the surface for capture crashes the
    // window. The assertions run on both.
    Future<void> shot(String name) async {
      await tester.pumpAndSettle();
      if (Platform.isIOS) await binding.takeScreenshot(name);
    }

    Future<void> tapText(String text) async {
      await tester.tap(find.text(text).last);
      await tester.pumpAndSettle();
    }

    Future<void> openSource(String label) async {
      await tester.tap(find.byTooltip('Add a progress photo').last);
      await tester.pumpAndSettle();
      await tapText(label);
    }

    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 50 && finder.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
    }

    Future<void> shootAndKeep({String? shotName}) async {
      await tester.tap(find.bySemanticsLabel('Take photo'));
      await waitFor(find.text('Use photo'));
      if (shotName != null) await shot(shotName);
      await tapText('Use photo');
      await waitFor(find.text('Added to the timeline'));
    }

    await tester.pumpWidget(ProviderScope(
      overrides: [
        CoreDeps.database.overrideWithValue(db),
        CoreDeps.photosDirectory.overrideWithValue(photosDir),
        CaptureDeps.photoSource.overrideWithValue(source),
        CameraDeps.session.overrideWith((ref) => GeneratedCamera(source)),
      ],
      child: const PhotoZoneApp(),
    ));
    await tester.pumpAndSettle();
    await shot('01_empty');

    // Create the first album.
    await tapText('Create your first album');
    await tester.enterText(find.byType(TextField), 'Skin');
    await tapText('Every week');
    await shot('02_album_form');
    await tapText('Create album');
    expect(find.text('Skin'), findsOneWidget);
    await shot('03_album_empty');

    // The camera inside the album: the first photo has nothing to line up
    // against, the second shows the first one faded over the preview.
    await openSource('Take a photo');
    expect(find.textContaining('Your first photo'), findsOneWidget);
    await shot('04a_camera_first');
    await shootAndKeep(shotName: '04b_camera_review');
    await openSource('Take a photo');
    expect(find.text('Last photo'), findsOneWidget);
    await tester.tap(find.text('No grid'));
    await tester.pumpAndSettle();
    await shot('04c_camera_ghost');
    await shootAndKeep();
    await shot('04_album_two_photos');

    // From the albums tab, a library photo goes to the filing screen.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await openSource('Choose from library');
    await waitFor(find.text('File this photo'));
    expect(find.text('File this photo'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Skin'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Week 3, less redness');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await shot('05_file_photo');
    await tester.scrollUntilVisible(
      find.text('Save to album'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Save to album'));
    await tester.pumpAndSettle();
    await tapText('Save to album');
    expect(find.byType(GridView), findsOneWidget);
    await shot('06_album_three_photos');

    // The viewer shows the note; deleting moves to the neighbour.
    await tester.tap(find.bySemanticsLabel(RegExp('Photo from')).first);
    await tester.pumpAndSettle();
    expect(find.text('1 of 3'), findsOneWidget);
    expect(find.text('Week 3, less redness'), findsOneWidget);
    await shot('07_viewer');
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tapText('Delete');
    expect(find.text('1 of 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    // Compare the first and latest photo, side by side and with the slider.
    await tester.tap(find.byTooltip('Compare'));
    await tester.pumpAndSettle();
    expect(find.text('Same day'), findsOneWidget);
    expect(find.textContaining('Before ·'), findsWidgets);
    await shot('08_compare_side_by_side');
    await tapText('Slider');
    await tester.drag(find.byType(SliderView), const Offset(-80, 0));
    await shot('09_compare_slider');
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Play the timeline: it starts on its own, stamps each photo, and from a
    // paused photo opens a comparison with the first.
    await tester.tap(find.byTooltip('Play your progress'));
    await tester.pumpAndSettle();
    expect(find.text('Day 1'), findsWidgets);
    await waitFor(find.text('2 of 2'));
    await shot('09a_timelapse_playing');
    await tester.tap(find.bySemanticsLabel('Pause'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Play'), findsOneWidget);
    await tester.drag(find.byType(Slider), const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(find.text('2 of 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Speed'));
    await tester.pumpAndSettle();
    expect(find.text('2×'), findsOneWidget);
    await tapText('Compare with Day 1');
    expect(find.text('Same day'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('2 of 2'), findsOneWidget, reason: 'still paused where it was');
    await shot('09b_timelapse_paused');
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    // Back home, the folder knows its timeline.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('2 photos'), findsOneWidget);
    expect(find.textContaining('Next photo'), findsOneWidget);
    await shot('10_home_with_album');

    // All photos tab, with a selection.
    await tester.tap(find.bySemanticsLabel('All photos'));
    await tester.pumpAndSettle();
    await tester.longPress(find.bySemanticsLabel(RegExp('Photo from')).first);
    await tester.pumpAndSettle();
    expect(find.text('1 selected'), findsOneWidget);
    await shot('11_all_photos_selecting');

    // The camera from the home screen asks which album first.
    await tester.tap(find.byTooltip('Cancel selection'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Albums'));
    await tester.pumpAndSettle();
    await openSource('Take a photo');
    expect(find.text('Which progress is this?'), findsOneWidget);
    await shot('12_camera_pick_album');
    await tapText('Skin');
    await waitFor(find.text('Last photo'));
    await shootAndKeep();
    expect(find.text('3 photos'), findsOneWidget);

    // Stored files are real and outside the picker's directory.
    final stored = photosDir.listSync();
    expect(stored, hasLength(3));
    expect(stored.every((f) => f.path.startsWith(photosDir.path)), isTrue);

    await tester.pumpWidget(const SizedBox());
    await db.close();
    await temp.delete(recursive: true);
  });
}
