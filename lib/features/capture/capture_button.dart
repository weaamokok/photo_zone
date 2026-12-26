import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_routes.dart';
import '../../core/widgets/circular_icon.dart';
import '../albums/widgets/album_picker_sheet.dart';
import 'capture_deps.dart';
import 'photo_source.dart';

/// Adds a progress photo.
///
/// The camera always shoots into an album, asking which one first when
/// [albumId] isn't set. A photo from the library goes straight into the
/// album's timeline, or anywhere else to the screen that files it.
class CaptureButton extends ConsumerStatefulWidget {
  const CaptureButton({
    super.key,
    this.albumId,
    this.look = CaptureLook.floating,
  });

  final int? albumId;
  final CaptureLook look;

  @override
  ConsumerState<CaptureButton> createState() => _CaptureButtonState();
}

class _CaptureButtonState extends ConsumerState<CaptureButton> {
  bool _busy = false;

  Future<void> _capture() async {
    final source = await showModalBottomSheet<CaptureSource>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final source in CaptureSource.values)
              ListTile(
                leading: Icon(source.icon),
                title: Text(source.label),
                onTap: () => Navigator.pop(context, source),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    if (source == CaptureSource.camera) {
      await _openCamera();
      return;
    }

    setState(() => _busy = true);
    try {
      final photo = await ref
          .read(CaptureDeps.captureController)
          .capture(source, albumId: widget.albumId);
      if (photo == null || !mounted) return;
      if (widget.albumId == null) {
        context.push(AppRoutes.filePhoto(photo.id));
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(
            content: Text('Added to the timeline'),
            duration: Duration(seconds: 2),
          ));
      }
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_captureErrorMessage(error))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The camera lines up against an album's last photo, so it needs to know
  /// the album before the shot rather than after.
  Future<void> _openCamera() async {
    var albumId = widget.albumId;
    if (albumId == null) {
      final album = await pickAlbum(context, title: 'Which progress is this?');
      if (album == null || !mounted) return;
      albumId = album.id;
    }
    // A message from the last photo would sit over the camera's controls.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    await context.push(AppRoutes.camera(albumId));
  }

  @override
  Widget build(BuildContext context) {
    return switch (widget.look) {
      CaptureLook.floating => Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: _busy
              ? const SizedBox.square(
                  dimension: 56,
                  child: Center(child: CircularProgressIndicator.adaptive()),
                )
              : CircularIcon(
                  size: 56,
                  icon: EneftyIcons.camera_outline,
                  tooltip: _tooltip,
                  color: Theme.of(context).colorScheme.primaryContainer,
                  onTap: _capture,
                ),
        ),
      CaptureLook.shutter => _Shutter(busy: _busy, onTap: _capture),
    };
  }
}

const _tooltip = 'Add a progress photo';

/// How the capture button is drawn where it sits.
enum CaptureLook {
  /// A round button floating over a screen's content.
  floating,

  /// A raised shutter in the middle of the navigation bar.
  shutter,
}

class _Shutter extends StatelessWidget {
  const _Shutter({required this.busy, required this.onTap});

  final bool busy;
  final VoidCallback onTap;

  static const size = 64.0;

  @override
  Widget build(BuildContext context) {
    // The page color behind the ring hides the bar's edge it sits across,
    // so it reads like the add button on the page.
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).colorScheme.surface,
      ),
      child: busy
          ? const SizedBox.square(
              dimension: size,
              child: Center(child: CircularProgressIndicator.adaptive()),
            )
          : CircularIcon(
              size: size,
              icon: EneftyIcons.camera_outline,
              tooltip: _tooltip,
              onTap: onTap,
            ),
    );
  }
}

/// image_picker reports denied access as a PlatformException with a code
/// containing "access_denied" or "denied".
String _captureErrorMessage(Exception error) {
  final text = error.toString().toLowerCase();
  if (text.contains('denied')) {
    return 'Photo Zone needs access to your camera and photos. '
        'You can allow it in Settings.';
  }
  return "Couldn't save that photo. Please try again.";
}
