import 'package:flutter_test/flutter_test.dart';
import 'package:photo_zone_app/data/album_repository.dart';
import 'package:photo_zone_app/data/data_deps.dart';
import 'package:photo_zone_app/data/photo_repository.dart';
import 'package:photo_zone_app/domain/domain.dart';

import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late AlbumRepository albums;
  late PhotoRepository photos;

  setUp(() async {
    env = await TestEnv.create();
    final container = env.container();
    albums = container.read(DataDeps.albumRepository);
    photos = container.read(DataDeps.photoRepository);
  });

  test('creates an album with a trimmed name and its reminder', () async {
    final album = await albums.create(
      name: '  Skin  ',
      color: 0xffE6A4B4,
      reminder: ReminderCadence.weekly,
    );

    expect(album.name, 'Skin');
    expect(album.color, 0xffE6A4B4);
    expect(album.reminder, ReminderCadence.weekly);
    expect(album.createdAt, testNow);
  });

  test('summaries count photos and know the first and latest', () async {
    final skin = await albums.create(
      name: 'Skin',
      color: 1,
      reminder: ReminderCadence.weekly,
    );
    final empty = await albums.create(name: 'Empty', color: 1);
    final first = await photos.addFromFile(
      await env.tempPhoto('1.jpg'),
      albumId: skin.id,
      takenAt: testNow.subtract(const Duration(days: 60)),
    );
    final latest = await photos.addFromFile(
      await env.tempPhoto('2.jpg'),
      albumId: skin.id,
    );

    final summaries = await albums.watchSummaries().first;
    final bySkin = summaries.singleWhere((s) => s.album.id == skin.id);
    final byEmpty = summaries.singleWhere((s) => s.album.id == empty.id);

    expect(bySkin.photoCount, 2);
    expect(bySkin.firstPhoto, first);
    expect(bySkin.latestPhoto, latest);
    expect(bySkin.nextPhotoDue, testNow.add(const Duration(days: 7)));
    expect(byEmpty.photoCount, 0);
    expect(byEmpty.latestPhoto, isNull);
    expect(byEmpty.nextPhotoDue, isNull);
  });

  test('the photos peeking from a folder are the three latest taken', () async {
    final album = await albums.create(name: 'Hair', color: 1);
    Future<ProgressPhoto> add(int daysAgo) async => photos.addFromFile(
          await env.tempPhoto('$daysAgo.jpg'),
          albumId: album.id,
          takenAt: testNow.subtract(Duration(days: daysAgo)),
        );
    final d10 = await add(10);
    final d2 = await add(2);
    final d5 = await add(5);
    // Imported last, but taken first: it isn't one of the latest.
    final d30 = await add(30);

    final summary = (await albums.watchSummaries().first).single;

    expect(summary.recentPhotos, [d2, d5, d10]);
    expect(summary.firstPhoto, d30);
  });

  test('newest album comes first', () async {
    final older = await albums.create(name: 'Older', color: 1);
    env.now = testNow.add(const Duration(days: 1));
    final newer = await albums.create(name: 'Newer', color: 1);

    final ids = (await albums.watchSummaries().first).map((s) => s.album.id);
    expect(ids, [newer.id, older.id]);
  });

  test('update changes name, color and reminder', () async {
    final album = await albums.create(name: 'Gym', color: 1);

    await albums.update(album.copyWith(
      name: 'Gym, back',
      color: 2,
      reminder: ReminderCadence.monthly,
    ));

    final updated = await albums.watchAlbum(album.id).first;
    expect(updated!.name, 'Gym, back');
    expect(updated.color, 2);
    expect(updated.reminder, ReminderCadence.monthly);
  });

  test('deleting an album deletes its photos and files, not others',
      () async {
    final skin = await albums.create(name: 'Skin', color: 1);
    final inAlbum = await photos.addFromFile(
      await env.tempPhoto('a.jpg'),
      albumId: skin.id,
    );
    final loose = await photos.addFromFile(await env.tempPhoto('b.jpg'));

    await albums.delete(skin.id);

    expect(await albums.watchAlbum(skin.id).first, isNull);
    expect(await photos.watchPhotos(PhotoScope.all).first, [loose]);
    expect(photos.fileFor(inAlbum).existsSync(), isFalse);
    expect(photos.fileFor(loose).existsSync(), isTrue);
  });
}
