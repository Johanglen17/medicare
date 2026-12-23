import 'package:flutter_test/flutter_test.dart';
import 'package:internship_app/services/media_activity_tracker.dart';

void main() {
  test('counts elapsed playback and excludes seeks and pauses', () {
    expect(continuousWatchMs(advance: 1000, elapsed: 1000, speed: 1), 1000);
    expect(continuousWatchMs(advance: 2000, elapsed: 1000, speed: 2), 1000);
    expect(continuousWatchMs(advance: 300000, elapsed: 1000, speed: 1), 0);
    expect(continuousWatchMs(advance: -10000, elapsed: 1000, speed: 1), 0);
    expect(continuousWatchMs(advance: 0, elapsed: 1000, speed: 1), 0);
    expect(continuousWatchMs(advance: 60000, elapsed: 60000, speed: 1), 0);
  });

  test('rewatching overlapping ranges does not increase coverage', () {
    final ranges = WatchedRange.merge([
      const WatchedRange(0, 120000),
      const WatchedRange(420000, 600000),
      const WatchedRange(30000, 90000),
      const WatchedRange(600000, 610000),
    ]);
    expect(ranges.map((r) => [r.start, r.end]), [
      [0, 120000],
      [420000, 610000],
    ]);
  });

  test('a forward seek does not add to elapsed watch time', () {
    var watched = 0;
    for (var i = 0; i < 120; i++) {
      watched += continuousWatchMs(advance: 1000, elapsed: 1000, speed: 1);
    }
    watched += continuousWatchMs(advance: 300000, elapsed: 100, speed: 1);
    for (var i = 0; i < 180; i++) {
      watched += continuousWatchMs(advance: 1000, elapsed: 1000, speed: 1);
    }
    expect(watched, 300000);
  });
}
