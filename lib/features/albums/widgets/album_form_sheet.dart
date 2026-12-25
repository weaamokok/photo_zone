import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/zone_button.dart';
import '../../../domain/domain.dart';
import '../album_form_controller.dart';
import '../albums_deps.dart';

/// Opens the album form; resolves to the saved album, or null if dismissed.
Future<Album?> showAlbumForm(BuildContext context, {Album? initial}) {
  return showModalBottomSheet<Album>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => AlbumFormSheet(initial: initial),
  );
}

class AlbumFormSheet extends ConsumerStatefulWidget {
  const AlbumFormSheet({super.key, this.initial});

  final Album? initial;

  @override
  ConsumerState<AlbumFormSheet> createState() => _AlbumFormSheetState();
}

class _AlbumFormSheetState extends ConsumerState<AlbumFormSheet> {
  late final _name = TextEditingController(text: widget.initial?.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final album =
        await ref.read(AlbumsDeps.form(widget.initial).notifier).submit(_name.text);
    if (album != null && mounted) Navigator.pop(context, album);
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(AlbumsDeps.form(widget.initial));
    final controller = ref.read(AlbumsDeps.form(widget.initial).notifier);
    final theme = Theme.of(context);
    final editing = widget.initial != null;

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              editing ? 'Edit album' : 'New progress album',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _name,
              autofocus: !editing,
              maxLength: maxAlbumNameLength,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'What are you tracking?',
                hintText: 'Skin, gym, balcony garden…',
                errorText: form.problem?.message,
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            Text('Folder color', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final color in AlbumPalette.colors)
                  _ColorDot(
                    color: color,
                    selected: form.color == color.value,
                    onTap: () => controller.selectColor(color.value),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Remind me to take the next photo',
                style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final cadence in ReminderCadence.values)
                  ChoiceChip(
                    label: Text(cadence.label),
                    selected: form.reminder == cadence,
                    onSelected: (_) => controller.selectReminder(cadence),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            ZoneButton(
              label: editing ? 'Save' : 'Create album',
              isLoading: form.saving,
              onTap: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final FolderColor color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${color.name} folder',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: FolderColors.of(context, color.value),
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? Theme.of(context).colorScheme.onSurface
                  : Colors.transparent,
              width: 2.5,
            ),
          ),
          child: selected
              ? const Icon(Icons.check, size: 20, color: FolderColors.ink)
              : null,
        ),
      ),
    );
  }
}
