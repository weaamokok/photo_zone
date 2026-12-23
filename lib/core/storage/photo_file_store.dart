import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

/// Keeps photo files in a directory the app owns.
///
/// Photos are copied in on import and referred to by file name only, so the
/// app keeps working when the OS moves its container (iOS does this on every
/// update) or clears the camera cache.
class PhotoFileStore {
  PhotoFileStore({required this.root, String Function()? newId})
      : _newId = newId ?? const Uuid().v4;

  final Directory root;
  final String Function() _newId;

  /// Copies [source] into the store and returns its new file name.
  Future<String> import(File source) async {
    await root.create(recursive: true);
    final extension = p.extension(source.path).toLowerCase();
    final fileName = '${_newId()}${extension.isEmpty ? '.jpg' : extension}';
    await source.copy(fileFor(fileName).path);
    return fileName;
  }

  File fileFor(String fileName) => File(p.join(root.path, fileName));

  /// Deletes a stored file; a file that is already gone is not an error.
  Future<void> delete(String fileName) async {
    final file = fileFor(fileName);
    if (await file.exists()) await file.delete();
  }
}
