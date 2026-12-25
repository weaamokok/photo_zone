/// A color offered for album folders, with the name screen readers say.
class FolderColor {
  const FolderColor(this.value, this.name);

  /// ARGB, as albums store it.
  final int value;
  final String name;
}

/// Folder colors offered when creating an album.
///
/// Add a color by adding a line; albums store the value itself, so removing
/// one never breaks an existing album.
abstract final class AlbumPalette {
  static const List<FolderColor> colors = [
    FolderColor(0xffB7C9F2, 'Periwinkle'),
    FolderColor(0xffE6A4B4, 'Rose'),
    FolderColor(0xffBFD8AF, 'Sage'),
    FolderColor(0xffE1C9FD, 'Lilac'),
    FolderColor(0xffD1D0F4, 'Lavender'),
    FolderColor(0xffF6D6A8, 'Apricot'),
  ];

  static const int defaultColor = 0xffB7C9F2;
}
