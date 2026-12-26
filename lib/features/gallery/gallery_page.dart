import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_routes.dart';
import '../../core/widgets/album_tag.dart';
import '../../core/widgets/async_body.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/state_message.dart';
import '../../data/data_deps.dart';
import '../../domain/domain.dart';
import '../albums/widgets/album_form_sheet.dart';
import '../albums/widgets/album_picker_sheet.dart';
import '../capture/capture_button.dart';
import 'gallery_deps.dart';
import 'widgets/photo_tile.dart';

/// A grid of the photos in [scope].
class GalleryPage extends ConsumerWidget {
  const GalleryPage({super.key, required this.scope});

  final PhotoScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(DataDeps.photos(scope));
    final selected = ref.watch(GalleryDeps.selection(scope));
    final selection = ref.read(GalleryDeps.selection(scope).notifier);

    // Keep the selection in step with what is on screen.
    ref.listen(DataDeps.photos(scope), (_, next) {
      if (next.value case final photos?) {
        selection.retainOnly(photos.map((p) => p.id));
      }
    });

    final selecting = selected.isNotEmpty;
    final album = switch (scope) {
      AlbumPhotos(:final albumId) => ref.watch(DataDeps.album(albumId)),
      _ => null,
    };

    // The album was deleted (here or elsewhere): nothing left to show.
    if (album case AsyncData(value: null)) {
      return const Scaffold(
        body: StateMessage(
          icon: EneftyIcons.folder_cross_outline,
          message: 'This album no longer exists.',
        ),
      );
    }

    return PopScope(
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) selection.clear();
      },
      child: Scaffold(
        appBar: selecting
            ? _SelectionBar(scope: scope, selected: selected)
            : AppBar(
                centerTitle: false,
                title: switch (scope) {
                  AllPhotos() => const Text('All photos'),
                  UnsortedPhotos() => const Text('Needs an album'),
                  AlbumPhotos() => switch (album?.value) {
                    final album? => AlbumTag(album: album),
                    null => const SizedBox.shrink(),
                  },
                },
                actions: [
                  if (scope is AlbumPhotos &&
                      (photos.value?.length ?? 0) >= 2) ...[
                    IconButton(
                      icon: const Icon(EneftyIcons.play_circle_outline),
                      tooltip: 'Play your progress',
                      onPressed: () => context.push(AppRoutes.timelapse(scope)),
                    ),
                    IconButton(
                      icon: const Icon(EneftyIcons.row_horizontal_outline),
                      tooltip: 'Compare',
                      onPressed: () => context.push(AppRoutes.compare(scope)),
                    ),
                  ],
                  if (album?.value case final album?) _AlbumMenu(album: album),
                ],
              ),
        floatingActionButton: switch (scope) {
          AlbumPhotos(:final albumId) when !selecting => CaptureButton(
            albumId: albumId,
          ),
          _ => null,
        },
        body: AsyncBody(
          value: photos,
          isEmpty: (photos) => photos.isEmpty,
          empty: StateMessage(
            icon: EneftyIcons.gallery_add_outline,
            message: switch (scope) {
              AlbumPhotos() =>
                'Add your first photo to start the timeline. '
                    'Take the next ones from the same spot and angle '
                    'to see the change clearly.',
              UnsortedPhotos() => 'Every photo has an album.',
              AllPhotos() => 'No photos yet. Tap the camera to add one.',
            },
          ),
          data: (photos) => GridView.builder(
            padding: const EdgeInsets.only(bottom: 120),
            itemCount: photos.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
              childAspectRatio: 3 / 4,
            ),
            itemBuilder: (context, index) {
              final photo = photos[index];
              return PhotoTile(
                key: ValueKey(photo.id),
                photo: photo,
                selecting: selecting,
                selected: selected.contains(photo.id),
                onLongPress: () => selection.toggle(photo.id),
                onTap: () => selecting
                    ? selection.toggle(photo.id)
                    : context.push(AppRoutes.viewer(scope, photo.id)),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SelectionBar extends ConsumerWidget implements PreferredSizeWidget {
  const _SelectionBar({required this.scope, required this.selected});

  final PhotoScope scope;
  final Set<int> selected;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.read(GalleryDeps.selection(scope).notifier);
    final photos = ref.read(DataDeps.photoRepository);
    final count = selected.length;

    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.close),
        tooltip: 'Cancel selection',
        onPressed: selection.clear,
      ),
      title: Text('$count selected'),
      actions: [
        if (count == 2)
          IconButton(
            icon: const Icon(EneftyIcons.row_horizontal_outline),
            tooltip: 'Compare these two',
            onPressed: () {
              final [first, second] = selected.toList();
              selection.clear();
              context.push(
                AppRoutes.compare(scope, beforeId: first, afterId: second),
              );
            },
          ),
        IconButton(
          icon: const Icon(EneftyIcons.folder_open_outline),
          tooltip: 'Move to album',
          onPressed: () async {
            final album = await pickAlbum(
              context,
              excludeAlbumId: switch (scope) {
                AlbumPhotos(:final albumId) => albumId,
                _ => null,
              },
            );
            if (album == null) return;
            await photos.moveToAlbum(selected, album.id);
            selection.clear();
          },
        ),
        IconButton(
          icon: const Icon(EneftyIcons.trash_outline),
          tooltip: 'Delete',
          onPressed: () async {
            final confirmed = await confirmDestructive(
              context,
              title: count == 1
                  ? 'Delete this photo?'
                  : 'Delete $count photos?',
              message: 'They will be removed from Photo Zone for good.',
              confirmLabel: 'Delete',
            );
            if (!confirmed) return;
            await photos.delete(selected);
            selection.clear();
          },
        ),
      ],
    );
  }
}

/// What the menu on an album can do. Add an action by adding a value.
enum _AlbumAction { edit, delete }

class _AlbumMenu extends ConsumerWidget {
  const _AlbumMenu({required this.album});

  final Album album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<_AlbumAction>(
      tooltip: 'Album options',
      onSelected: (action) async {
        switch (action) {
          case _AlbumAction.edit:
            await showAlbumForm(context, initial: album);
          case _AlbumAction.delete:
            final confirmed = await confirmDestructive(
              context,
              title: 'Delete "${album.name}"?',
              message:
                  'The album and every photo in it will be removed '
                  'for good.',
              confirmLabel: 'Delete album',
            );
            if (!confirmed || !context.mounted) return;
            await ref.read(DataDeps.albumRepository).delete(album.id);
            if (context.mounted) context.pop();
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: _AlbumAction.edit, child: Text('Edit album')),
        PopupMenuItem(value: _AlbumAction.delete, child: Text('Delete album')),
      ],
    );
  }
}
