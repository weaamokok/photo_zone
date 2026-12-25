import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';

import '../../domain/domain.dart';
import '../theme/app_theme.dart';

/// An album's name on a pill in its folder color.
class AlbumTag extends StatelessWidget {
  const AlbumTag({super.key, required this.album});

  final Album album;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 16, 6),
      decoration: BoxDecoration(
        color: FolderColors.of(context, album.color),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(EneftyIcons.folder_2_outline, size: 20, color: FolderColors.ink),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              album.name,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, color: FolderColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}
