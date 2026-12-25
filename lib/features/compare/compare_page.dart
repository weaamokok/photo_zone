import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/dates.dart';
import '../../core/widgets/async_body.dart';
import '../../core/widgets/photo_image.dart';
import '../../core/widgets/state_message.dart';
import '../../data/data_deps.dart';
import '../../domain/domain.dart';
import 'compare_controller.dart';
import 'compare_deps.dart';
import 'compare_mode.dart';
import 'compare_pair.dart';

/// Two photos from [request]'s timeline, to see what changed between them.
class ComparePage extends ConsumerWidget {
  const ComparePage({super.key, required this.request});

  final CompareRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(DataDeps.photos(request.scope));
    final state = ref.watch(CompareDeps.compare(request));
    final pair = switch (photos.value) {
      final photos? => ComparePair.resolve(
          photos,
          beforeId: state.beforeId,
          afterId: state.afterId,
        ),
      null => null,
    };

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Compare'),
            if (pair != null)
              Text(
                _gap(pair.daysApart),
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
      body: AsyncBody(
        value: photos,
        isEmpty: (_) => pair == null,
        empty: const StateMessage(
          icon: EneftyIcons.gallery_add_outline,
          message: 'Add at least two photos to compare them.',
        ),
        data: (photos) => _CompareBody(
          request: request,
          state: state,
          pair: pair!,
          timeline: ComparePair.oldestFirst(photos),
        ),
      ),
    );
  }

  static String _gap(int days) => switch (days) {
        0 => 'Same day',
        1 => '1 day apart',
        _ => '$days days apart',
      };
}

class _CompareBody extends ConsumerWidget {
  const _CompareBody({
    required this.request,
    required this.state,
    required this.pair,
    required this.timeline,
  });

  final CompareRequest request;
  final CompareState state;
  final ComparePair pair;
  final List<ProgressPhoto> timeline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(CompareDeps.compare(request).notifier);
    final picked = switch (state.side) {
      CompareSide.before => pair.before,
      CompareSide.after => pair.after,
    };

    return SafeArea(
      top: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SegmentedButton<CompareMode>(
              showSelectedIcon: false,
              segments: [
                for (final mode in CompareMode.values)
                  ButtonSegment(
                    value: mode,
                    icon: Icon(mode.icon),
                    label: Text(mode.label),
                  ),
              ],
              selected: {state.mode},
              onSelectionChanged: (modes) => controller.setMode(modes.single),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: state.mode.view(pair: pair),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: SegmentedButton<CompareSide>(
              showSelectedIcon: false,
              segments: [
                for (final side in CompareSide.values)
                  ButtonSegment(
                    value: side,
                    label: Text(
                      '${side.label} · ${formatShortDay(switch (side) {
                        CompareSide.before => pair.before.takenAt,
                        CompareSide.after => pair.after.takenAt,
                      })}',
                    ),
                  ),
              ],
              selected: {state.side},
              onSelectionChanged: (sides) => controller.setSide(sides.single),
            ),
          ),
          Text(
            'Tap a photo to change the ${state.side.label.toLowerCase()} one',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 88,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: timeline.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final photo = timeline[index];
                return _TimelineThumb(
                  key: ValueKey(photo.id),
                  photo: photo,
                  side: photo.id == pair.before.id
                      ? CompareSide.before
                      : (photo.id == pair.after.id ? CompareSide.after : null),
                  active: photo.id == picked.id,
                  onTap: () => controller.pick(photo, pair),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _TimelineThumb extends ConsumerWidget {
  const _TimelineThumb({
    super.key,
    required this.photo,
    required this.side,
    required this.active,
    required this.onTap,
  });

  final ProgressPhoto photo;

  /// The side this photo is shown on, if it is one of the two.
  final CompareSide? side;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final side = this.side;

    return Semantics(
      button: true,
      selected: side != null,
      label: [
        'Photo from ${formatDay(photo.takenAt)}',
        if (side != null) side.label.toLowerCase(),
      ].join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 66,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              width: 3,
              color: switch (side) {
                null => Colors.transparent,
                _ when active => scheme.primary,
                _ => scheme.outline,
              },
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: Stack(
              fit: StackFit.expand,
              children: [
                PhotoImage(
                  file: ref.watch(DataDeps.photoRepository).fileFor(photo),
                  decodeWidth: 66,
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: ColoredBox(
                    color: Colors.black54,
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        side?.label ?? formatShortDay(photo.takenAt),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
