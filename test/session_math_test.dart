import 'package:flutter_test/flutter_test.dart';
import 'package:miband_heart_rate/core/session_math.dart';
import 'package:miband_heart_rate/models/hr_session.dart';

List<HrPoint> pointsOf(List<(int, int)> pairs) => [for (final (ts, bpm) in pairs) HrPoint(ts, bpm)];

void main() {
  group('splitByGaps', () {
    test('empty input gives no segments', () {
      expect(splitByGaps([]), isEmpty);
    });

    test('continuous samples stay in one segment', () {
      final segments = splitByGaps(pointsOf([(0, 70), (1000, 71), (2000, 72)]));
      expect(segments, hasLength(1));
      expect(segments.first, hasLength(3));
    });

    test('gap larger than threshold splits segments', () {
      final segments = splitByGaps(pointsOf([(0, 70), (1000, 71), (7001, 72), (8000, 73)]));
      expect(segments, hasLength(2));
      expect(segments[0].map((p) => p.ts), [0, 1000]);
      expect(segments[1].map((p) => p.ts), [7001, 8000]);
    });
  });

  group('downsample', () {
    test('returns input unchanged when below limit', () {
      final points = pointsOf([(0, 70), (1000, 71)]);
      expect(downsample(points, 600), same(points));
    });

    test('keeps peaks and stays time ordered', () {
      final points = [
        for (var i = 0; i < 5000; i++) HrPoint(i * 1000, i == 2500 ? 190 : 70 + (i % 5)),
      ];
      final reduced = downsample(points, 600);
      expect(reduced.length, lessThanOrEqualTo(600));
      expect(reduced.map((p) => p.bpm).reduce((a, b) => a > b ? a : b), 190);
      for (var i = 1; i < reduced.length; i++) {
        expect(reduced[i].ts, greaterThanOrEqualTo(reduced[i - 1].ts));
      }
    });
  });

  group('computeStats', () {
    test('computes count/avg/max/min and gap total', () {
      final stats = computeStats(pointsOf([(0, 60), (1000, 80), (601000, 100)]));
      expect(stats.count, 3);
      expect(stats.avg, 80);
      expect(stats.max, 100);
      expect(stats.min, 60);
      expect(stats.gapMs, 600000);
    });

    test('empty input gives zeros', () {
      final stats = computeStats([]);
      expect(stats.count, 0);
      expect(stats.gapMs, 0);
    });
  });

  group('clipSpans', () {
    final sessionStart = DateTime.fromMillisecondsSinceEpoch(10000);
    final sessionEnd = DateTime.fromMillisecondsSinceEpoch(20000);

    ForwardSpan span(int startMs, int endMs) => ForwardSpan(
          start: DateTime.fromMillisecondsSinceEpoch(startMs),
          end: DateTime.fromMillisecondsSinceEpoch(endMs),
          profile: 'p',
        );

    test('drops non-overlapping spans', () {
      expect(clipSpans([span(0, 9999), span(20001, 30000)], sessionStart, sessionEnd), isEmpty);
    });

    test('clips spans to the session range', () {
      final clipped = clipSpans([span(5000, 15000), span(12000, 25000)], sessionStart, sessionEnd);
      expect(clipped, hasLength(2));
      expect(clipped[0].start, sessionStart);
      expect(clipped[0].end.millisecondsSinceEpoch, 15000);
      expect(clipped[1].start.millisecondsSinceEpoch, 12000);
      expect(clipped[1].end, sessionEnd);
    });
  });
}
