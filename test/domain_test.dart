import 'package:flutter_test/flutter_test.dart';
import 'package:photo_zone_app/core/format/dates.dart';
import 'package:photo_zone_app/domain/domain.dart';

void main() {
  group('PhotoScope', () {
    test('round-trips through its URL segment', () {
      for (final scope in [
        PhotoScope.all,
        PhotoScope.unsorted,
        PhotoScope.album(42),
      ]) {
        expect(PhotoScope.tryParse(scope.segment), scope);
      }
    });

    test('rejects unknown segments', () {
      expect(PhotoScope.tryParse('nope'), isNull);
    });
  });

  test('a reminder cadence knows when the next photo is due', () {
    final last = DateTime(2026, 12, 1);
    expect(ReminderCadence.none.nextDueAfter(last), isNull);
    expect(ReminderCadence.weekly.nextDueAfter(last), DateTime(2026, 12, 8));
  });

  test('relative days read naturally', () {
    final now = DateTime(2026, 12, 10, 18);
    expect(relativeDay(DateTime(2026, 12, 10, 1), now: now), 'today');
    expect(relativeDay(DateTime(2026, 12, 9, 23), now: now), 'yesterday');
    expect(relativeDay(DateTime(2026, 12, 11), now: now), 'tomorrow');
    expect(relativeDay(DateTime(2026, 12, 5), now: now), '5 days ago');
    expect(relativeDay(DateTime(2026, 12, 13), now: now), 'in 3 days');
  });
}
