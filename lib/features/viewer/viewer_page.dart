import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

import '../../app/app_routes.dart';
import '../../core/format/dates.dart';
import '../../core/widgets/album_tag.dart';
import '../../core/widgets/async_body.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/photo_image.dart';
import '../../data/data_deps.dart';
import '../../domain/domain.dart';

/// Swipes through the photos in [scope], starting at [initialPhotoId].
class ViewerPage extends ConsumerWidget {
  const ViewerPage({
    super.key,
    required this.scope,
    required this.initialPhotoId,
  });

  final PhotoScope scope;
  final int initialPhotoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: AsyncBody(
        value: ref.watch(DataDeps.photos(scope)),
        data: (photos) => photos.isEmpty
            ? const _ClosesWhenEmpty()
            : _PhotoPager(photos: photos, initialPhotoId: initialPhotoId),
      ),
    );
  }
}

/// The last photo was deleted; leave the viewer.
class _ClosesWhenEmpty extends StatefulWidget {
  const _ClosesWhenEmpty();

  @override
  State<_ClosesWhenEmpty> createState() => _ClosesWhenEmptyState();
}

class _ClosesWhenEmptyState extends State<_ClosesWhenEmpty> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.canPop()) context.pop();
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _PhotoPager extends ConsumerStatefulWidget {
  const _PhotoPager({required this.photos, required this.initialPhotoId});

  final List<ProgressPhoto> photos;
  final int initialPhotoId;

  @override
  ConsumerState<_PhotoPager> createState() => _PhotoPagerState();
}

class _PhotoPagerState extends ConsumerState<_PhotoPager> {
  late int _currentId = widget.initialPhotoId;
  late final PageController _pages = PageController(initialPage: _indexOf(_currentId));
  bool _chromeVisible = true;

  int _indexOf(int photoId) {
    final index = widget.photos.indexWhere((p) => p.id == photoId);
    return index < 0 ? 0 : index;
  }

  @override
  void didUpdateWidget(covariant _PhotoPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The current photo was deleted: stay at the same position, which now
    // holds its neighbour.
    if (!widget.photos.any((p) => p.id == _currentId)) {
      final oldIndex = oldWidget.photos.indexWhere((p) => p.id == _currentId);
      final index = oldIndex.clamp(0, widget.photos.length - 1);
      _currentId = widget.photos[index].id;
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _delete(ProgressPhoto photo) async {
    final confirmed = await confirmDestructive(
      context,
      title: 'Delete this photo?',
      message: 'It will be removed from Photo Zone for good.',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;
    await ref.read(DataDeps.photoRepository).delete([photo.id]);
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    final current = photos[_indexOf(_currentId)];
    final repository = ref.watch(DataDeps.photoRepository);

    return Stack(
      children: [
        PhotoViewGallery.builder(
          pageController: _pages,
          itemCount: photos.length,
          gaplessPlayback: true,
          onPageChanged: (index) => setState(() => _currentId = photos[index].id),
          builder: (context, index) {
            final photo = photos[index];
            return PhotoViewGalleryPageOptions.customChild(
              minScale: PhotoViewComputedScale.contained,
              initialScale: PhotoViewComputedScale.contained,
              heroAttributes: PhotoViewHeroAttributes(tag: 'photo-${photo.id}'),
              onTapUp: (_, _, _) =>
                  setState(() => _chromeVisible = !_chromeVisible),
              child: PhotoImage(
                file: repository.fileFor(photo),
                fit: BoxFit.contain,
              ),
            );
          },
        ),
        if (_chromeVisible) ...[
          Align(
            alignment: Alignment.topCenter,
            child: _TopBar(index: _indexOf(_currentId), count: photos.length),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _PhotoDetails(
              photo: current,
              onEdit: () => context.push(AppRoutes.filePhoto(current.id)),
              onDelete: () => _delete(current),
            ),
          ),
        ],
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            tooltip: 'Back',
            onPressed: () => context.pop(),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Text(
              '${index + 1} of $count',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoDetails extends ConsumerWidget {
  const _PhotoDetails({
    required this.photo,
    required this.onEdit,
    required this.onDelete,
  });

  final ProgressPhoto photo;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albumId = photo.albumId;
    final album = albumId == null ? null : ref.watch(DataDeps.album(albumId)).value;
    final note = photo.note;

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black87],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 32, 8, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (album != null) ...[
                      AlbumTag(album: album),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      formatDay(photo.takenAt),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (note != null)
                      Text(
                        note,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70),
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(EneftyIcons.edit_2_outline, color: Colors.white),
                tooltip: 'Edit details',
                onPressed: onEdit,
              ),
              IconButton(
                icon: const Icon(EneftyIcons.trash_outline, color: Colors.redAccent),
                tooltip: 'Delete',
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
