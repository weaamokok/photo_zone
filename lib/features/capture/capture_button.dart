import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_routes.dart';
import '../../core/widgets/circular_icon.dart';
import 'capture_deps.dart';
import 'photo_source.dart';

/// Adds a progress photo.
///
/// Inside an album ([albumId] set) the photo goes straight into its timeline.
/// Anywhere else it opens the screen to file it.
class CaptureButton extends ConsumerStatefulWidget {
  const CaptureButton({super.key, this.albumId});

  final int? albumId;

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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: _busy
          ? const SizedBox.square(
              dimension: 56,
              child: Center(child: CircularProgressIndicator.adaptive()),
            )
          : CircularIcon(
              size: 56,
              icon: EneftyIcons.camera_outline,
              tooltip: 'Add a progress photo',
              color: Theme.of(context).colorScheme.primaryContainer,
              onTap: _capture,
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
