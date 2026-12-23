import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_zone_app/domain/domain.dart';
import 'package:photo_zone_app/features/gallery/gallery_deps.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  test('toggles photos in and out of the selection', () {
    final provider = GalleryDeps.selection(PhotoScope.all);
    final sub = container.listen(provider, (_, _) {});
    addTearDown(sub.close);
    final selection = container.read(provider.notifier);

    selection
      ..toggle(1)
      ..toggle(2)
      ..toggle(1);
    expect(container.read(provider), {2});

    selection.clear();
    expect(container.read(provider), isEmpty);
  });

  test('drops photos that are no longer shown', () {
    final provider = GalleryDeps.selection(PhotoScope.album(3));
    final sub = container.listen(provider, (_, _) {});
    addTearDown(sub.close);
    final selection = container.read(provider.notifier)
      ..toggle(1)
      ..toggle(2);

    selection.retainOnly([2, 5]);

    expect(container.read(provider), {2});
  });

  test('each gallery has its own selection', () {
    final all = GalleryDeps.selection(PhotoScope.all);
    final album = GalleryDeps.selection(PhotoScope.album(3));
    final subs = [
      container.listen(all, (_, _) {}),
      container.listen(album, (_, _) {}),
    ];
    addTearDown(() {
      for (final sub in subs) {
        sub.close();
      }
    });

    container.read(all.notifier).toggle(1);

    expect(container.read(all), {1});
    expect(container.read(album), isEmpty);
  });
}
