import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_zone_app/domain/domain.dart';
import 'package:photo_zone_app/features/timelapse/playback_options.dart';
import 'package:photo_zone_app/features/timelapse/progress_stamp.dart';
import 'package:photo_zone_app/features/timelapse/timelapse_deps.dart';

void main() {
  group('progress stamp', () {
    final start = DateTime(2026, 1, 31, 18);

    String stampAt(DateTime last, DateTime date) =>
        ProgressStamp.forTimeline(start, last).label(date);

    test('counts days, weeks or months by how long the timeline spans', () {
      expect(StampUnit.forSpan(start, DateTime(2026, 2, 13)), StampUnit.day);
      expect(StampUnit.forSpan(start, DateTime(2026, 2, 14)), StampUnit.week);
      expect(StampUnit.forSpan(start, DateTime(2026, 5, 30)), StampUnit.week);
      expect(StampUnit.forSpan(start, DateTime(2026, 5, 31)), StampUnit.month);
    });

    test('counts calendar days, so a late first photo is still day 1', () {
      final last = DateTime(2026, 2, 5);
      expect(stampAt(last, DateTime(2026, 1, 31, 23)), 'Day 1');
      expect(stampAt(last, DateTime(2026, 2, 1, 7)), 'Day 2');
    });

    test('a week turns on the seventh day', () {
      final last = DateTime(2026, 3, 30);
      expect(stampAt(last, DateTime(2026, 2, 6)), 'Week 1');
      expect(stampAt(last, DateTime(2026, 2, 7)), 'Week 2');
    });

    test('a month turns on the same day of the month, not at its start', () {
      final last = DateTime(2026, 12, 1);
      expect(stampAt(last, DateTime(2026, 2, 28)), 'Month 1');
      expect(stampAt(last, DateTime(2026, 3, 30)), 'Month 2');
      expect(stampAt(last, DateTime(2026, 3, 31)), 'Month 3');
    });
  });

  group('player', () {
    const scope = PhotoScope.all;
    const frame = PlaybackSpeed.baseFrame;

    void withPlayer(void Function(FakeAsync, ProviderContainer) body) {
      fakeAsync((async) {
        final container = ProviderContainer();
        final sub = container.listen(TimelapseDeps.player(scope), (_, _) {});
        body(async, container);
        sub.close();
        container.dispose();
      });
    }

    test('plays to the latest, holds there, then starts over', () {
      withPlayer((async, container) {
        int index() => container.read(TimelapseDeps.player(scope)).index;
        container.read(TimelapseDeps.player(scope).notifier).play(3);

        async.elapse(frame);
        expect(index(), 1);
        async.elapse(frame);
        expect(index(), 2);
        async.elapse(frame * 2);
        expect(index(), 2, reason: 'the latest photo is held');
        async.elapse(frame);
        expect(index(), 0);
      });
    });

    test('scrubbing stops it on the photo dragged to', () {
      withPlayer((async, container) {
        final player = container.read(TimelapseDeps.player(scope).notifier);
        player.play(4);
        player.seek(2);
        async.elapse(frame * 5);
        final state = container.read(TimelapseDeps.player(scope));
        expect((state.index, state.playing), (2, false));
      });
    });

    test('play from the latest starts over instead of only holding', () {
      withPlayer((async, container) {
        final player = container.read(TimelapseDeps.player(scope).notifier);
        player.seek(3);
        player.play(4);
        expect(container.read(TimelapseDeps.player(scope)).index, 0);
        async.elapse(frame);
        expect(container.read(TimelapseDeps.player(scope)).index, 1);
      });
    });

    test('a faster speed takes effect from the next photo', () {
      withPlayer((async, container) {
        final player = container.read(TimelapseDeps.player(scope).notifier);
        player.play(5);
        player.cycleSpeed(); // 1× → 2×
        async.elapse(frame);
        expect(container.read(TimelapseDeps.player(scope)).index, 1);
        async.elapse(frame * .5);
        expect(container.read(TimelapseDeps.player(scope)).index, 2);
      });
    });
  });
}
