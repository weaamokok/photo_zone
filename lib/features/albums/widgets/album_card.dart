import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core_deps.dart';
import '../../../core/format/dates.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/photo_image.dart';
import '../../../data/data_deps.dart';
import '../../../domain/domain.dart';

/// An album drawn as a folder: a tab with its name, the latest photos
/// tucked inside with only their top edges showing, and a front flap with
/// where the timeline stands.
class AlbumCard extends ConsumerWidget {
  const AlbumCard({super.key, required this.summary, required this.onTap});

  final AlbumSummary summary;
  final VoidCallback onTap;

  /// How far the prints stand out above the front flap.
  static const _peek = 60.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final album = summary.album;
    final color = FolderColors.of(context, album.color);
    // The inside of a folder is a shade darker than its front.
    final inside = Color.lerp(color, FolderColors.ink, .12)!;
    final now = ref.watch(CoreDeps.clock)();
    final due = summary.nextPhotoDue;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Semantics(
      button: true,
      label: [
        album.name,
        _countLabel(summary.photoCount),
        if (due != null) _dueLabel(due, now),
      ].join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _FolderBack(color: inside, rtl: rtl),
                ),
              ),
              PositionedDirectional(
                end: 0,
                top: 0,
                height: _FolderBack.tabHeight,
                width: _FolderBack.tabWidth,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 34, end: 16),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      album.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: FolderColors.ink,
                      ),
                    ),
                  ),
                ),
              ),
              // Prints stand a little taller than the folder's back.
              PositionedDirectional(
                start: 22,
                top: _FolderBack.tabHeight - 8,
                child: _Prints(photos: summary.recentPhotos),
              ),
              Padding(
                padding: const EdgeInsets.only(top: _FolderBack.tabHeight + _peek),
                child: _FrontFlap(
                  color: color,
                  child: _Timeline(summary: summary, now: now),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The back of the folder with its tab, drawn as one piece so the tab rises
/// out of it in a smooth curve.
class _FolderBack extends CustomPainter {
  const _FolderBack({required this.color, required this.rtl});

  static const tabHeight = 30.0;
  static const tabWidth = 170.0;
  static const _radius = 14.0;
  static const _rise = 26.0;

  final Color color;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const t = tabHeight;
    const r = _radius;
    final tabStart = w - tabWidth;
    final path = Path()
      ..moveTo(0, t + r)
      ..quadraticBezierTo(0, t, r, t)
      ..lineTo(tabStart - _rise, t)
      ..cubicTo(tabStart - _rise / 3, t, tabStart - _rise / 3, 0, tabStart + _rise / 3, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, h - r)
      ..quadraticBezierTo(w, h, w - r, h)
      ..lineTo(r, h)
      ..quadraticBezierTo(0, h, 0, h - r)
      ..close();
    if (rtl) {
      canvas
        ..translate(w, 0)
        ..scale(-1, 1);
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_FolderBack old) => old.color != color || old.rtl != rtl;
}

/// The latest photos as prints standing in the folder, oldest at the back.
/// With no photos yet, one blank print waits for the first.
class _Prints extends ConsumerWidget {
  const _Prints({required this.photos});

  final List<ProgressPhoto> photos;

  static const _width = 78.0;
  static const _height = 104.0;
  static const _overlap = 44.0;

  /// A small fan, so the prints read as a stack, not a row of tiles.
  static const _tilts = [-.09, .04, .12];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(DataDeps.photoRepository);
    final backToFront = photos.reversed.toList();
    final count = backToFront.isEmpty ? 1 : backToFront.length;

    return SizedBox(
      width: _width + _overlap * (count - 1),
      height: _height,
      child: Stack(
        children: [
          for (var i = 0; i < count; i++)
            PositionedDirectional(
              start: _overlap * i,
              top: 0,
              child: Transform.rotate(
                angle: _tilts[(i + _tilts.length - count) % _tilts.length],
                child: _Print(
                  child: backToFront.isEmpty
                      ? null
                      : PhotoImage(
                          file: repository.fileFor(backToFront[i]),
                          decodeWidth: _width,
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Print extends StatelessWidget {
  const _Print({this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _Prints._width,
      height: _Prints._height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: child == null ? Colors.white.withValues(alpha: .55) : Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: const [
          BoxShadow(color: Color(0x22000000), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: child == null
          ? null
          : ClipRRect(borderRadius: BorderRadius.circular(2), child: child),
    );
  }
}

class _FrontFlap extends StatelessWidget {
  const _FrontFlap({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PhysicalShape(
      clipper: const _FlapShape(),
      color: color,
      elevation: 2,
      shadowColor: const Color(0x66000000),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 100),
        padding: const EdgeInsetsDirectional.fromSTEB(18, 20, 18, 14),
        child: child,
      ),
    );
  }
}

/// The front of the folder: rounded corners and a shallow finger notch in
/// the middle of its top edge, through which the prints show.
class _FlapShape extends CustomClipper<Path> {
  const _FlapShape();

  static const _radius = 14.0;
  static const _notchWidth = 64.0;
  static const _notchDepth = 10.0;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    const r = _radius;
    final mid = w / 2;
    const half = _notchWidth / 2;
    return Path()
      ..moveTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(mid - half, 0)
      ..cubicTo(mid - half / 2, 0, mid - half / 2, _notchDepth, mid, _notchDepth)
      ..cubicTo(mid + half / 2, _notchDepth, mid + half / 2, 0, mid + half, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, h - r)
      ..quadraticBezierTo(w, h, w - r, h)
      ..lineTo(r, h)
      ..quadraticBezierTo(0, h, 0, h - r)
      ..close();
  }

  @override
  bool shouldReclip(_FlapShape oldClipper) => false;
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.summary, required this.now});

  final AlbumSummary summary;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final first = summary.firstPhoto;
    final due = summary.nextPhotoDue;

    return DefaultTextStyle.merge(
      style: const TextStyle(color: FolderColors.ink),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _countLabel(summary.photoCount),
            style: text.titleMedium?.copyWith(
              color: FolderColors.ink,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            first == null
                ? 'Take the first photo to start'
                : 'Since ${formatDay(first.takenAt)}',
          ),
          if (due != null) ...[
            const SizedBox(height: 6),
            Text(
              _dueLabel(due, now),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ],
      ),
    );
  }
}

String _countLabel(int count) => switch (count) {
      0 => 'No photos yet',
      1 => '1 photo',
      _ => '$count photos',
    };

String _dueLabel(DateTime due, DateTime now) {
  final days = daysBetween(now, due);
  if (days < 0) return 'Next photo overdue';
  if (days == 0) return 'Next photo due today';
  return 'Next photo ${relativeDay(due, now: now)}';
}
