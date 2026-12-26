import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_routes.dart';
import '../../core/format/dates.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/album_tag.dart';
import '../../core/widgets/async_body.dart';
import '../../core/widgets/option_button.dart';
import '../../core/widgets/state_message.dart';
import '../../data/data_deps.dart';
import '../../domain/domain.dart';
import 'progress_stamp.dart';
import 'timelapse_deps.dart';
import 'widgets/timelapse_frame.dart';

/// Every photo in [scope], oldest to latest, played as a flipbook.
class TimelapsePage extends ConsumerWidget {
  const TimelapsePage({super.key, required this.scope});

  final PhotoScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final album = switch (scope) {
      AlbumPhotos(:final albumId) => ref.watch(DataDeps.album(albumId)).value,
      _ => null,
    };

    // Dark like the camera, so the photos are the brightest thing on screen.
    return Theme(
      data: AppTheme.dark,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: kToolbarHeight,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(EneftyIcons.close_outline),
                      tooltip: 'Close',
                      onPressed: () => context.pop(),
                    ),
                    Expanded(
                      child: Center(
                        child: album == null ? null : AlbumTag(album: album),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: AsyncBody(
                  value: ref.watch(DataDeps.photos(scope)),
                  isEmpty: (photos) => photos.length < 2,
                  empty: const StateMessage(
                    icon: EneftyIcons.gallery_add_outline,
                    message: 'Add at least two photos to play your progress.',
                  ),
                  data: (photos) => _Player(
                    scope: scope,
                    timeline: Timeline.oldestFirst(photos),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Player extends ConsumerStatefulWidget {
  const _Player({required this.scope, required this.timeline});

  final PhotoScope scope;
  final List<ProgressPhoto> timeline;

  @override
  ConsumerState<_Player> createState() => _PlayerState();
}

class _PlayerState extends ConsumerState<_Player> {
  /// Photos decoded ahead of the one showing, so none flashes in late.
  static const _lookAhead = 2;

  List<ProgressPhoto> get _timeline => widget.timeline;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _preload(0);
      // Starting on its own is the point of a flipbook, but not for
      // someone who asked for less motion: they press play.
      if (!MediaQuery.disableAnimationsOf(context)) {
        ref.read(TimelapseDeps.player(widget.scope).notifier).play(_timeline.length);
      }
    });
  }

  @override
  void didUpdateWidget(_Player old) {
    super.didUpdateWidget(old);
    if (old.timeline.length != _timeline.length) {
      final controller = ref.read(TimelapseDeps.player(widget.scope).notifier);
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => controller.resize(_timeline.length),
      );
    }
  }

  void _preload(int from) {
    final files = ref.read(DataDeps.photoRepository);
    for (var i = from; i <= from + _lookAhead; i++) {
      final photo = _timeline[i % _timeline.length];
      precacheImage(TimelapseFrame.imageFor(context, files.fileFor(photo)), context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = TimelapseDeps.player(widget.scope);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    ref.listen(provider.select((s) => s.index), (_, index) => _preload(index));

    final index = state.index.clamp(0, _timeline.length - 1);
    final photo = _timeline[index];
    final stamp = ProgressStamp.forTimeline(
      _timeline.first.takenAt,
      _timeline.last.takenAt,
    );
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Center(
              child: GestureDetector(
                onTap: () => controller.toggle(_timeline.length),
                child: TimelapseFrame(
                  photo: photo,
                  image: TimelapseFrame.imageFor(
                    context,
                    ref.watch(DataDeps.photoRepository).fileFor(photo),
                  ),
                  stamp: stamp.label(photo.takenAt),
                  transition: reduceMotion
                      ? Duration.zero
                      : state.transition.duration(state.speed),
                  position: 'photo ${index + 1} of ${_timeline.length}',
                ),
              ),
            ),
          ),
        ),
        _Scrubber(
          index: index,
          timeline: _timeline,
          onChanged: controller.seek,
        ),
        // Room for the compare button is kept while playing, so the
        // controls don't jump when it appears.
        SizedBox(
          height: 48,
          child: AnimatedOpacity(
            opacity: !state.playing && index > 0 ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: IgnorePointer(
              ignoring: state.playing || index == 0,
              child: TextButton.icon(
                icon: const Icon(EneftyIcons.row_horizontal_outline),
                label: Text('Compare with ${stamp.label(_timeline.first.takenAt)}'),
                onPressed: () => context.push(
                  AppRoutes.compare(
                    widget.scope,
                    beforeId: _timeline.first.id,
                    afterId: photo.id,
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              OptionButton(
                icon: EneftyIcons.flash_outline,
                label: state.speed.label,
                tooltip: 'Speed',
                onPressed: controller.cycleSpeed,
              ),
              _PlayButton(
                playing: state.playing,
                onPressed: () => controller.toggle(_timeline.length),
              ),
              OptionButton(
                icon: state.transition.icon,
                label: state.transition.label,
                tooltip: 'Between photos',
                onPressed: reduceMotion ? null : controller.cycleTransition,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Scrubber extends StatelessWidget {
  const _Scrubber({
    required this.index,
    required this.timeline,
    required this.onChanged,
  });

  final int index;
  final List<ProgressPhoto> timeline;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final small = Theme.of(context).textTheme.bodySmall?.copyWith(color: muted);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Slider(
            value: index.toDouble(),
            max: (timeline.length - 1).toDouble(),
            divisions: timeline.length - 1,
            semanticFormatterCallback: (value) =>
                'Photo ${value.round() + 1} of ${timeline.length}',
            onChanged: (value) => onChanged(value.round()),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(formatShortDay(timeline.first.takenAt), style: small),
                const Spacer(),
                Text('${index + 1} of ${timeline.length}', style: small),
                const Spacer(),
                Text(formatShortDay(timeline.last.takenAt), style: small),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.playing, required this.onPressed});

  final bool playing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: playing ? 'Pause' : 'Play',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 72,
          height: 72,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
          child: Icon(
            playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
            color: Colors.black,
            size: 40,
          ),
        ),
      ),
    );
  }
}
