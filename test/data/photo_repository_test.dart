import 'package:flutter_test/flutter_test.dart';
import 'package:photo_zone_app/data/data_deps.dart';
import 'package:photo_zone_app/data/photo_repository.dart';
import 'package:photo_zone_app/domain/domain.dart';

import '../support/test_env.dart';

void main() {
  late TestEnv env;
  late PhotoRepository photos;

  setUp(() async {
    env = await TestEnv.create();
    photos = env.container().read(DataDeps.photoRepository);
  });

  test('a photo survives its temporary source being deleted', () async {
    final source = await env.tempPhoto();

    final photo = await photos.addFromFile(source);
    await source.delete();

    final stored = photos.fileFor(photo);
    expect(stored.existsSync(), isTrue);
    expect(stored.parent.path, env.photosDir.path);
    expect(photo.fileName, isNot(contains('/')));
    expect(photo.takenAt, testNow);
  });

  test('scopes split photos between albums and unsorted', () async {
    final albums = env.container().read(DataDeps.albumRepository);
    final skin = await albums.create(name: 'Skin', color: 1);
    final inSkin =
        await photos.addFromFile(await env.tempPhoto('a.jpg'), albumId: skin.id);
    final loose = await photos.addFromFile(await env.tempPhoto('b.jpg'));

    expect(await photos.watchPhotos(PhotoScope.album(skin.id)).first, [inSkin]);
    expect(await photos.watchPhotos(PhotoScope.unsorted).first, [loose]);
    expect(
      (await photos.watchPhotos(PhotoScope.all).first).map((p) => p.id),
      unorderedEquals([inSkin.id, loose.id]),
    );
  });

  test('photos come newest first', () async {
    final older = await photos.addFromFile(
      await env.tempPhoto('old.jpg'),
      takenAt: testNow.subtract(const Duration(days: 30)),
    );
    final newer = await photos.addFromFile(await env.tempPhoto('new.jpg'));

    expect(await photos.watchPhotos(PhotoScope.all).first, [newer, older]);
  });

  test('moving files photos into an album and back', () async {
    final albums = env.container().read(DataDeps.albumRepository);
    final plants = await albums.create(name: 'Plants', color: 1);
    final photo = await photos.addFromFile(await env.tempPhoto());

    await photos.moveToAlbum([photo.id], plants.id);
    expect((await photos.watchPhoto(photo.id).first)!.albumId, plants.id);

    await photos.moveToAlbum([photo.id], null);
    expect((await photos.watchPhoto(photo.id).first)!.albumId, isNull);
  });

  test('a blank note is stored as no note', () async {
    final photo = await photos.addFromFile(await env.tempPhoto());

    await photos.setNote(photo.id, '  week 3, less redness ');
    expect((await photos.watchPhoto(photo.id).first)!.note,
        'week 3, less redness');

    await photos.setNote(photo.id, '   ');
    expect((await photos.watchPhoto(photo.id).first)!.note, isNull);
  });

  test('deleting removes the rows and the files', () async {
    final a = await photos.addFromFile(await env.tempPhoto('a.jpg'));
    final b = await photos.addFromFile(await env.tempPhoto('b.jpg'));
    final keep = await photos.addFromFile(await env.tempPhoto('c.jpg'));

    await photos.delete([a.id, b.id]);

    expect(await photos.watchPhotos(PhotoScope.all).first, [keep]);
    expect(photos.fileFor(a).existsSync(), isFalse);
    expect(photos.fileFor(b).existsSync(), isFalse);
    expect(photos.fileFor(keep).existsSync(), isTrue);
  });
}
