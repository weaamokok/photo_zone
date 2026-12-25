import 'package:flutter_test/flutter_test.dart';
import 'package:photo_zone_app/data/data_deps.dart';
import 'package:photo_zone_app/domain/domain.dart';
import 'package:photo_zone_app/features/albums/album_form_controller.dart';
import 'package:photo_zone_app/features/albums/albums_deps.dart';

import '../support/test_env.dart';

void main() {
  late TestEnv env;

  setUp(() async => env = await TestEnv.create());

  test('rejects a blank or too long name without saving', () async {
    final container = env.container();
    final provider = AlbumsDeps.form(null);
    final sub = container.listen(provider, (_, _) {});
    addTearDown(sub.close);

    expect(await container.read(provider.notifier).submit('   '), isNull);
    expect(container.read(provider).problem, AlbumNameProblem.blank);

    final long = 'x' * (maxAlbumNameLength + 1);
    expect(await container.read(provider.notifier).submit(long), isNull);
    expect(container.read(provider).problem, AlbumNameProblem.tooLong);

    expect(
      await container.read(DataDeps.albumRepository).watchSummaries().first,
      isEmpty,
    );
  });

  test('creates an album with the chosen color and reminder', () async {
    final container = env.container();
    final provider = AlbumsDeps.form(null);
    final sub = container.listen(provider, (_, _) {});
    addTearDown(sub.close);

    container.read(provider.notifier)
      ..selectColor(AlbumPalette.colors[1].value)
      ..selectReminder(ReminderCadence.biweekly);
    final album = await container.read(provider.notifier).submit('Skin');

    expect(album!.name, 'Skin');
    expect(album.color, AlbumPalette.colors[1].value);
    expect(album.reminder, ReminderCadence.biweekly);
    expect(container.read(provider).problem, isNull);
  });

  test('edits an existing album in place', () async {
    final container = env.container();
    final existing = await container
        .read(DataDeps.albumRepository)
        .create(name: 'Gym', color: AlbumPalette.colors[0].value);
    final provider = AlbumsDeps.form(existing);
    final sub = container.listen(provider, (_, _) {});
    addTearDown(sub.close);

    expect(container.read(provider).color, existing.color);
    container.read(provider.notifier).selectReminder(ReminderCadence.weekly);
    final saved = await container.read(provider.notifier).submit('Gym, legs');

    final stored = await container
        .read(DataDeps.albumRepository)
        .watchAlbum(existing.id)
        .first;
    expect(saved!.id, existing.id);
    expect(stored!.name, 'Gym, legs');
    expect(stored.reminder, ReminderCadence.weekly);
  });
}
