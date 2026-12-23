/// Folder colors offered when creating an album, as ARGB values.
///
/// Add a color by adding a line; albums store the value itself, so removing
/// one never breaks an existing album.
abstract final class AlbumPalette {
  static const List<int> colors = [
    0xffB7C9F2,
    0xffE6A4B4,
    0xffBFD8AF,
    0xffE1C9FD,
    0xffD1D0F4,
    0xffF6D6A8,
  ];

  static const int defaultColor = 0xffB7C9F2;
}
