import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core_deps.dart';
import '../../../core/format/dates.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/photo_image.dart';
import '../../../data/data_deps.dart';
import '../../../domain/domain.dart';

/// An album drawn as a folder: a tab with its name, and a body showing its
/// latest photo and where the timeline stands.
class AlbumCard extends ConsumerWidget {
  const AlbumCard({super.key, required this.summary, required this.onTap});

  final AlbumSummary summary;
  final VoidCallback onTap;

  static const tabRadius = BorderRadiusDirectional.only(
    topStart: Radius.circular(60),
    topEnd: Radius.circular(10),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final album = summary.album;
    final color = FolderColors.of(context, album.color);
    final latest = summary.latestPhoto;
    final now = ref.watch(CoreDeps.clock)();

    return Semantics(
      button: true,
      label: '${album.name}, ${_countLabel(summary.photoCount)}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                height: 30,
                constraints: const BoxConstraints(minWidth: 90, maxWidth: 200),
                padding: const EdgeInsetsDirectional.only(start: 24, end: 12),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: tabRadius,
                ),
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
              Container(
                height: 150,
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadiusDirectional.only(
                    topStart: Radius.circular(10),
                    bottomStart: Radius.circular(10),
                    bottomEnd: Radius.circular(10),
                  ),
                ),
                child: Row(
                  children: [
                    if (latest != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox.square(
                          dimension: 126,
                          child: PhotoImage(
                            file: ref
                                .watch(DataDeps.photoRepository)
                                .fileFor(latest),
                            decodeWidth: 126,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                    ],
                    Expanded(child: _Timeline(summary: summary, now: now)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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
          if (first == null)
            const Text('Take the first photo to start')
          else
            Text('Since ${formatDay(first.takenAt)}'),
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
