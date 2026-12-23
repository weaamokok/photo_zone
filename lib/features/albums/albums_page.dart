import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stacked_card_carousel/stacked_card_carousel.dart';

import '../../app/app_routes.dart';
import '../../core/widgets/async_body.dart';
import '../../core/widgets/circular_icon.dart';
import '../../core/widgets/state_message.dart';
import '../../core/widgets/zone_button.dart';
import '../../data/data_deps.dart';
import '../../domain/domain.dart';
import 'albums_deps.dart';
import 'widgets/album_card.dart';
import 'widgets/album_form_sheet.dart';

/// Home: every progress album as a stack of folders.
class AlbumsPage extends ConsumerWidget {
  const AlbumsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaries = ref.watch(DataDeps.albumSummaries);
    final unsorted = ref.watch(AlbumsDeps.unsortedCount);
    final theme = Theme.of(context);

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Your progress',
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                CircularIcon(
                  icon: EneftyIcons.add_outline,
                  tooltip: 'New album',
                  onTap: () => _createAlbum(context),
                ),
              ],
            ),
          ),
          if (unsorted > 0)
            _UnsortedBanner(
              count: unsorted,
              onTap: () => context.push(AppRoutes.gallery(PhotoScope.unsorted)),
            ),
          const Divider(),
          Expanded(
            child: AsyncBody(
              value: summaries,
              isEmpty: (summaries) => summaries.isEmpty,
              empty: StateMessage(
                icon: EneftyIcons.folder_add_outline,
                message: 'Make an album for each thing you track. '
                    'Every photo you add lands in its timeline, '
                    'ready to compare.',
                action: SizedBox(
                  width: 240,
                  child: ZoneButton(
                    label: 'Create your first album',
                    onTap: () => _createAlbum(context),
                  ),
                ),
              ),
              data: (summaries) => StackedCardCarousel(
                initialOffset: 2,
                spaceBetweenItems: 200,
                items: [
                  for (final summary in summaries)
                    AlbumCard(
                      key: ValueKey(summary.album.id),
                      summary: summary,
                      onTap: () => context.push(
                        AppRoutes.gallery(PhotoScope.album(summary.album.id)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _createAlbum(BuildContext context) async {
    final album = await showAlbumForm(context);
    if (album != null && context.mounted) {
      context.push(AppRoutes.gallery(PhotoScope.album(album.id)));
    }
  }
}

class _UnsortedBanner extends StatelessWidget {
  const _UnsortedBanner({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Material(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(15),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          leading: Icon(
            EneftyIcons.gallery_import_outline,
            color: scheme.onSecondaryContainer,
          ),
          title: Text(
            count == 1
                ? '1 photo needs an album'
                : '$count photos need an album',
            style: TextStyle(color: scheme.onSecondaryContainer),
          ),
          trailing: Icon(
            Icons.chevron_right,
            color: scheme.onSecondaryContainer,
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
