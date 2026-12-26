import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/core_deps.dart';
import '../../core/format/dates.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/album_tag.dart';
import '../../core/widgets/state_message.dart';
import '../../data/data_deps.dart';
import '../../domain/domain.dart';
import '../capture/capture_deps.dart';
import '../capture/photo_source.dart';
import 'camera_deps.dart';
import 'camera_options.dart';
import 'camera_session.dart';
import 'shot_controller.dart';
import 'widgets/camera_viewfinder.dart';

/// Takes the next photo for an album, lined up against the last one.
class CameraPage extends ConsumerWidget {
  const CameraPage({super.key, required this.albumId});

  final int albumId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = CameraDeps.shot(albumId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final album = ref.watch(DataDeps.album(albumId)).value;
    final ghost = ref
        .watch(DataDeps.photos(PhotoScope.album(albumId)))
        .value
        ?.firstOrNull;

    ref.listen(provider.select((s) => s.phase), (_, phase) {
      switch (phase) {
        case Saved():
          _added(context);
          context.pop();
        case Framing(lastShotFailed: true):
          _say(context, "Couldn't take that photo. Please try again.");
        default:
      }
    });

    // A camera is always dark, whatever the app's theme.
    return Theme(
      data: AppTheme.dark,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              _TopBar(album: album, state: state, onSwitchLens: controller.switchLens),
              Expanded(
                child: switch (state.phase) {
                  Unavailable(:final problem) =>
                    _Unavailable(problem: problem, albumId: albumId),
                  _ => Column(
                      children: [
                        _Hint(ghost: ghost, phase: state.phase),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Center(
                              child: CameraViewfinder(state: state, ghost: ghost),
                            ),
                          ),
                        ),
                        if (ghost != null && state.phase is! Reviewing)
                          _GhostSlider(
                            value: state.options.ghostOpacity,
                            onChanged: controller.setGhostOpacity,
                          ),
                        _Controls(state: state, controller: controller),
                      ],
                    ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _added(BuildContext context) =>
      _say(context, 'Added to the timeline');

  static void _say(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ));
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.album,
    required this.state,
    required this.onSwitchLens,
  });

  final Album? album;
  final ShotState state;
  final VoidCallback onSwitchLens;

  @override
  Widget build(BuildContext context) {
    final album = this.album;
    return SizedBox(
      height: kToolbarHeight,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(EneftyIcons.close_outline),
            tooltip: 'Close camera',
            onPressed: () => context.pop(),
          ),
          Expanded(
            child: Center(child: album == null ? null : AlbumTag(album: album)),
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch_outlined),
            tooltip: switch (state.options.lens) {
              CameraLens.back => 'Switch to the front camera',
              CameraLens.front => 'Switch to the back camera',
            },
            onPressed: state.canSwitchLens ? onSwitchLens : null,
          ),
        ],
      ),
    );
  }
}

class _Hint extends ConsumerWidget {
  const _Hint({required this.ghost, required this.phase});

  final ProgressPhoto? ghost;
  final ShotPhase phase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ghost = this.ghost;
    final text = switch (phase) {
      Reviewing() => 'Happy with it? It goes at the end of the timeline.',
      _ when ghost == null =>
        'Your first photo. Next time it shows here, so you can line up '
            'the same way.',
      _ => 'Line up with your photo from '
          '${relativeDay(ghost.takenAt, now: ref.watch(CoreDeps.clock)())}.',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white70),
      ),
    );
  }
}

class _GhostSlider extends StatelessWidget {
  const _GhostSlider({required this.value, required this.onChanged});

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Row(
        children: [
          const Icon(EneftyIcons.layer_outline, color: Colors.white70, size: 20),
          const SizedBox(width: 8),
          const Text('Last photo', style: TextStyle(color: Colors.white70)),
          Expanded(
            child: Slider(
              value: value,
              onChanged: onChanged,
              semanticFormatterCallback: (v) => '${(v * 100).round()}% visible',
            ),
          ),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.state, required this.controller});

  final ShotState state;
  final ShotController controller;

  @override
  Widget build(BuildContext context) {
    final options = state.options;
    final phase = state.phase;

    if (phase is Reviewing || phase is Saving) {
      final saving = phase is Saving;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: saving ? null : controller.retake,
                child: const Text('Retake'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: saving ? null : () => _keep(context),
                child: saving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                      )
                    : const Text('Use photo'),
              ),
            ),
          ],
        ),
      );
    }

    final ready = phase is Framing || phase is CountingDown;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _OptionButton(
            icon: options.grid.icon,
            label: options.grid.label,
            onPressed: controller.cycleGrid,
          ),
          _Shutter(
            countingDown: phase is CountingDown,
            onPressed: ready ? controller.shoot : null,
          ),
          _OptionButton(
            icon: EneftyIcons.timer_outline,
            label: options.timer.label,
            onPressed: phase is Framing ? controller.cycleTimer : null,
          ),
        ],
      ),
    );
  }

  Future<void> _keep(BuildContext context) async {
    try {
      await controller.keep();
    } on Exception {
      if (context.mounted) {
        CameraPage._say(context, "Couldn't save that photo. Please try again.");
      }
    }
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88,
      child: TextButton(
        style: TextButton.styleFrom(foregroundColor: Colors.white),
        onPressed: onPressed,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _Shutter extends StatelessWidget {
  const _Shutter({required this.countingDown, required this.onPressed});

  final bool countingDown;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: countingDown ? 'Cancel timer' : 'Take photo',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 76,
          height: 76,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: onPressed == null ? Colors.white38 : Colors.white,
              shape: countingDown ? BoxShape.rectangle : BoxShape.circle,
              borderRadius: countingDown ? BorderRadius.circular(8) : null,
            ),
            margin: countingDown ? const EdgeInsets.all(14) : EdgeInsets.zero,
          ),
        ),
      ),
    );
  }
}

class _Unavailable extends ConsumerWidget {
  const _Unavailable({required this.problem, required this.albumId});

  final CameraProblem problem;
  final int albumId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StateMessage(
      icon: EneftyIcons.camera_slash_outline,
      message: switch (problem) {
        CameraProblem.accessDenied =>
          'Photo Zone needs camera access to line up your photos. '
              'You can allow it in Settings.',
        CameraProblem.noCamera => "This device doesn't have a camera.",
        CameraProblem.failed => "The camera couldn't start.",
      },
      action: TextButton(
        onPressed: () async {
          final photo = await ref
              .read(CaptureDeps.captureController)
              .capture(CaptureSource.library, albumId: albumId);
          if (photo != null && context.mounted) {
            CameraPage._added(context);
            context.pop();
          }
        },
        child: const Text('Choose from library instead'),
      ),
    );
  }
}
