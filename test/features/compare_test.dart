import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_zone_app/app/app_routes.dart';
import 'package:photo_zone_app/domain/domain.dart';
import 'package:photo_zone_app/features/compare/compare_controller.dart';
import 'package:photo_zone_app/features/compare/compare_deps.dart';
import 'package:photo_zone_app/features/compare/compare_mode.dart';
import 'package:photo_zone_app/features/compare/compare_pair.dart';

ProgressPhoto photo(int id, int day) => ProgressPhoto(
      id: id,
      albumId: 1,
      fileName: '$id.jpg',
      takenAt: DateTime(2026, 11, day),
    );

void main() {
  // Newest first, as the repository returns them.
  final photos = [photo(4, 20), photo(3, 10), photo(2, 5), photo(1, 1)];

  group('resolve', () {
    test('defaults to the first and latest photo', () {
      final pair = ComparePair.resolve(photos)!;
      expect((pair.before.id, pair.after.id), (1, 4));
      expect(pair.daysApart, 19);
    });

    test('puts the earlier photo first whatever order the ids come in', () {
      final pair = ComparePair.resolve(photos, beforeId: 3, afterId: 2)!;
      expect((pair.before.id, pair.after.id), (2, 3));
    });

    test('falls back when a chosen photo was deleted', () {
      final pair = ComparePair.resolve(photos, beforeId: 99, afterId: 2)!;
      expect((pair.before.id, pair.after.id), (1, 2));
    });

    test('never shows one photo on both sides', () {
      // The chosen after was deleted and the before is the latest photo.
      final pair = ComparePair.resolve(photos, beforeId: 4, afterId: 99)!;
      expect((pair.before.id, pair.after.id), (1, 4));
    });

    test('orders photos taken at the same moment by when they were added', () {
      final sameDay = [photo(7, 3), photo(6, 3)];
      final pair = ComparePair.resolve(sameDay)!;
      expect((pair.before.id, pair.after.id), (6, 7));
    });

    test('needs two photos', () {
      expect(ComparePair.resolve([photo(1, 1)]), isNull);
    });
  });

  group('picking', () {
    late ProviderContainer container;
    const request = CompareRequest(AlbumPhotos(1));

    setUp(() {
      container = ProviderContainer();
      addTearDown(container.dispose);
      final sub =
          container.listen(CompareDeps.compare(request), (_, _) {});
      addTearDown(sub.close);
    });

    CompareController controller() =>
        container.read(CompareDeps.compare(request).notifier);

    ComparePair current() {
      final state = container.read(CompareDeps.compare(request));
      return ComparePair.resolve(
        photos,
        beforeId: state.beforeId,
        afterId: state.afterId,
      )!;
    }

    test('replaces the photo on the active side', () {
      controller().pick(photos[1], current()); // day 10, after side
      expect((current().before.id, current().after.id), (1, 3));
    });

    test('a pick that crosses the other side swaps them and stays active', () {
      controller()
        ..setSide(CompareSide.after)
        ..pick(photos[2], current()); // day 5 → after = 2, before = 1
      controller()
        ..setSide(CompareSide.before)
        ..pick(photos[1], current()); // day 10 is later than the after

      final state = container.read(CompareDeps.compare(request));
      expect((current().before.id, current().after.id), (2, 3));
      expect(state.side, CompareSide.after);
    });

    test('tapping a photo already shown switches to its side', () {
      controller().pick(photos.last, current()); // the before photo
      final state = container.read(CompareDeps.compare(request));
      expect(state.side, CompareSide.before);
      expect((current().before.id, current().after.id), (1, 4));
    });
  });

  test('compare links carry the chosen photos only when there are some', () {
    expect(AppRoutes.compare(const AlbumPhotos(3)), '/compare/3');
    expect(
      AppRoutes.compare(PhotoScope.all, beforeId: 1, afterId: 2),
      '/compare/all?before=1&after=2',
    );
  });
}
