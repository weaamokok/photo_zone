import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_body.dart';
import '../../../data/data_deps.dart';
import '../../../domain/domain.dart';
import 'album_form_sheet.dart';

/// Lets the user pick an album, or create one on the spot.
Future<Album?> pickAlbum(
  BuildContext context, {
  String title = 'Move to album',
  int? excludeAlbumId,
}) {
  return showModalBottomSheet<Album>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) =>
        _AlbumPickerSheet(title: title, excludeAlbumId: excludeAlbumId),
  );
}

class _AlbumPickerSheet extends ConsumerWidget {
  const _AlbumPickerSheet({required this.title, this.excludeAlbumId});

  final String title;
  final int? excludeAlbumId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaries = ref.watch(DataDeps.albumSummaries);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .6,
      ),
      child: AsyncBody(
        value: summaries,
        data: (summaries) {
          final albums = [
            for (final s in summaries)
              if (s.album.id != excludeAlbumId) s.album,
          ];
          return ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: Text(title, style: const TextStyle(fontSize: 16)),
              ),
              for (final album in albums)
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: FolderColors.of(context, album.color),
                    child: const Icon(
                      EneftyIcons.folder_2_outline,
                      color: FolderColors.ink,
                    ),
                  ),
                  title: Text(album.name),
                  onTap: () => Navigator.pop(context, album),
                ),
              ListTile(
                leading: const CircleAvatar(child: Icon(EneftyIcons.add_outline)),
                title: const Text('New album'),
                onTap: () async {
                  final created = await showAlbumForm(context);
                  if (created != null && context.mounted) {
                    Navigator.pop(context, created);
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
