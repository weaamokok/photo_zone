import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_routes.dart';
import '../../core/format/dates.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_body.dart';
import '../../core/widgets/photo_image.dart';
import '../../core/widgets/state_message.dart';
import '../../core/widgets/zone_button.dart';
import '../../data/data_deps.dart';
import '../../domain/domain.dart';
import '../albums/widgets/album_form_sheet.dart';
import 'capture_deps.dart';

/// Files a photo: which album it belongs to, when it was taken, and a note.
class FilePhotoPage extends ConsumerWidget {
  const FilePhotoPage({super.key, required this.photoId});

  final int photoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(DataDeps.photo(photoId));
    return Scaffold(
      appBar: AppBar(
        title: Text(
          photo.value?.albumId == null ? 'File this photo' : 'Edit details',
        ),
      ),
      body: AsyncBody(
        value: photo,
        isEmpty: (photo) => photo == null,
        empty: const StateMessage(
          icon: EneftyIcons.gallery_slash_outline,
          message: 'This photo was deleted.',
        ),
        data: (photo) => _FilePhotoForm(photo: photo!),
      ),
    );
  }
}

class _FilePhotoForm extends ConsumerStatefulWidget {
  const _FilePhotoForm({required this.photo});

  final ProgressPhoto photo;

  @override
  ConsumerState<_FilePhotoForm> createState() => _FilePhotoFormState();
}

class _FilePhotoFormState extends ConsumerState<_FilePhotoForm> {
  // The form edits the photo as it was when the screen opened, so saving
  // other fields does not reset what the user is typing.
  late final ProgressPhoto _photo = widget.photo;
  late final _note = TextEditingController(text: _photo.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate(DateTime current) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isAfter(now) ? now : current,
      firstDate: DateTime(2000),
      lastDate: now,
      helpText: 'When was this photo taken?',
    );
    if (picked == null) return;
    // Keep the time of day so photos from the same day stay in order.
    ref.read(CaptureDeps.filePhoto(_photo).notifier).setTakenAt(
          DateTime(picked.year, picked.month, picked.day, current.hour,
              current.minute, current.second),
        );
  }

  Future<void> _newAlbum() async {
    final album = await showAlbumForm(context);
    if (album != null) {
      ref.read(CaptureDeps.filePhoto(_photo).notifier).toggleAlbum(album.id);
    }
  }

  Future<void> _save() async {
    final albumId = await ref
        .read(CaptureDeps.filePhoto(_photo).notifier)
        .save(note: _note.text);
    if (!mounted) return;
    // A fresh, unsorted photo was just filed: show it in its album. Editing
    // an already filed photo returns to wherever the user came from.
    final justFiled = _photo.albumId == null && albumId != null;
    if (justFiled) {
      context.pushReplacement(AppRoutes.gallery(PhotoScope.album(albumId)));
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(CaptureDeps.filePhoto(_photo));
    final controller = ref.read(CaptureDeps.filePhoto(_photo).notifier);
    final albums = ref.watch(DataDeps.albumSummaries);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: AspectRatio(
            aspectRatio: 3 / 4,
            child: PhotoImage(
              file: ref.watch(DataDeps.photoRepository).fileFor(_photo),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text('Which progress is this?', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final summary in albums.value ?? const <AlbumSummary>[])
              ChoiceChip(
                label: Text(summary.album.name),
                selected: draft.albumId == summary.album.id,
                selectedColor: FolderColors.of(context, summary.album.color),
                checkmarkColor: FolderColors.ink,
                labelStyle: draft.albumId == summary.album.id
                    ? const TextStyle(color: FolderColors.ink)
                    : null,
                onSelected: (_) => controller.toggleAlbum(summary.album.id),
              ),
            ActionChip(
              avatar: const Icon(EneftyIcons.add_outline, size: 18),
              label: const Text('New album'),
              onPressed: _newAlbum,
            ),
          ],
        ),
        const SizedBox(height: 24),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(EneftyIcons.calendar_outline),
          title: const Text('Taken on'),
          subtitle: Text(formatDay(draft.takenAt)),
          trailing: TextButton(
            onPressed: () => _pickDate(draft.takenAt),
            child: const Text('Change'),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          minLines: 2,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Note (optional)',
            hintText: 'How is it going? Anything you changed?',
          ),
        ),
        const SizedBox(height: 28),
        ZoneButton(
          label: draft.albumId == null ? 'Keep unsorted' : 'Save to album',
          isLoading: draft.saving,
          onTap: _save,
        ),
      ],
    );
  }
}
