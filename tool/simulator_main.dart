// Runs the app on a simulator with a pretend camera, since simulators have
// none. Not part of the app: `flutter run -t tool/simulator_main.dart`.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:photo_zone_app/app/app.dart';
import 'package:photo_zone_app/core/core_deps.dart';
import 'package:photo_zone_app/features/camera/camera_deps.dart';
import 'package:photo_zone_app/features/camera/camera_options.dart';
import 'package:photo_zone_app/features/camera/camera_session.dart';
import 'package:photo_zone_app/features/camera/shot_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Print every error in full, not only the first, while trying things out.
  FlutterError.onError =
      (details) => FlutterError.dumpErrorToConsole(details, forceReport: true);
  final documents = await getApplicationDocumentsDirectory();
  final shots = await getTemporaryDirectory();
  runApp(
    ProviderScope(
      overrides: [
        CoreDeps.photosDirectory.overrideWithValue(
          Directory(p.join(documents.path, 'photos')),
        ),
        CameraDeps.session.overrideWith((ref) => PretendCamera(shots)),
      ],
      observers: const [_ShotLog()],
      child: const PhotoZoneApp(),
    ),
  );
}

/// Prints each step the camera screen goes through, to trace where a shot
/// stops while trying the app.
final class _ShotLog extends ProviderObserver {
  const _ShotLog();

  @override
  void didAddProvider(ProviderObserverContext context, Object? value) =>
      _log('open', context, value);

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) =>
      _log('step', context, newValue);

  @override
  void didDisposeProvider(ProviderObserverContext context) =>
      _log('closed', context, null);

  void _log(String what, ProviderObserverContext context, Object? value) {
    final name = context.provider.name;
    if (name != 'shot' && name != 'cameraSession') return;
    final detail = value is ShotState ? value.phase.runtimeType : '';
    debugPrint('CAMERA $what $name $detail');
  }
}

/// A scene with a figure that sways slowly, so lining up against the last
/// photo's overlay can be tried by waiting for the right moment.
class PretendCamera implements CameraSession {
  PretendCamera(this.dir);

  final Directory dir;
  final _time = ValueNotifier<double>(0);
  var _lens = CameraLens.back;
  var _count = 0;

  @override
  List<CameraLens> get lenses => CameraLens.values;

  @override
  Future<void> start(CameraLens lens) async => _lens = lens;

  @override
  Widget preview() => _PretendPreview(time: _time, lens: _lens);

  @override
  Future<File> takePicture() async {
    const size = Size(900, 1200);
    final recorder = ui.PictureRecorder();
    _Scene(_time.value, _lens).paint(Canvas(recorder), size);
    final image = await recorder
        .endRecording()
        .toImage(size.width.toInt(), size.height.toInt());
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File(
      '${dir.path}/pretend_${DateTime.now().microsecondsSinceEpoch}_${_count++}.png',
    );
    await file.writeAsBytes(png!.buffer.asUint8List());
    return file;
  }

  @override
  // The notifier is left to the garbage collector: a preview being torn
  // down in the same frame may still read it.
  Future<void> dispose() async {}
}

class _PretendPreview extends StatefulWidget {
  const _PretendPreview({required this.time, required this.lens});

  final ValueNotifier<double> time;
  final CameraLens lens;

  @override
  State<_PretendPreview> createState() => _PretendPreviewState();
}

class _PretendPreviewState extends State<_PretendPreview>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(
      (elapsed) => widget.time.value = elapsed.inMilliseconds / 1000,
    )..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.time,
      builder: (context, t, _) => CustomPaint(
        size: Size.infinite,
        painter: _Scene(t, widget.lens),
      ),
    );
  }
}

class _Scene extends CustomPainter {
  const _Scene(this.t, this.lens);

  final double t;
  final CameraLens lens;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          lens == CameraLens.back
              ? const [Color(0xffD9E4DD), Color(0xff8FA89A)]
              : const [Color(0xffF3DCE2), Color(0xffB88A98)],
        ),
    );
    // Sways side to side and leans in and out, like someone settling a pose.
    final cx = size.width * (.5 + .12 * math.sin(t * .9));
    final scale = 1 + .08 * math.sin(t * .6);
    final unit = size.width / 10 * scale;
    final ink = Paint()..color = const Color(0xff3B3036);
    canvas
      ..drawCircle(Offset(cx, size.height * .36), unit * 1.5, ink)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, size.height * .36 + unit * 4.6),
            width: unit * 5.2,
            height: unit * 5,
          ),
          Radius.circular(unit * 2),
        ),
        ink,
      );
  }

  @override
  bool shouldRepaint(_Scene old) => old.t != t || old.lens != lens;
}
