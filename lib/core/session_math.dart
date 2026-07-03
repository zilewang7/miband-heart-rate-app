/// Pure helpers for session data: gap detection, downsampling, stats.
library;

import 'dart:math' as math;

import '../models/hr_session.dart';

/// Sample gaps larger than this count as "no data" holes.
const int sessionGapThresholdMs = 5000;

/// Splits samples into contiguous segments at gaps > [gapMs].
List<List<HrPoint>> splitByGaps(List<HrPoint> points, {int gapMs = sessionGapThresholdMs}) {
  if (points.isEmpty) return [];
  final segments = <List<HrPoint>>[];
  var current = <HrPoint>[points.first];
  for (var i = 1; i < points.length; i++) {
    if (points[i].ts - points[i - 1].ts > gapMs) {
      segments.add(current);
      current = <HrPoint>[];
    }
    current.add(points[i]);
  }
  segments.add(current);
  return segments;
}

/// Reduces to at most [maxPoints] while keeping peaks: buckets by index and
/// emits each bucket's min and max sample in time order.
List<HrPoint> downsample(List<HrPoint> points, int maxPoints) {
  if (points.length <= maxPoints || maxPoints < 2) return points;
  final bucketCount = maxPoints ~/ 2;
  final bucketSize = points.length / bucketCount;
  final result = <HrPoint>[];
  for (var b = 0; b < bucketCount; b++) {
    final from = (b * bucketSize).floor();
    final to = math.min(((b + 1) * bucketSize).floor(), points.length);
    if (from >= to) continue;
    var minPoint = points[from];
    var maxPoint = points[from];
    for (var i = from + 1; i < to; i++) {
      if (points[i].bpm < minPoint.bpm) minPoint = points[i];
      if (points[i].bpm > maxPoint.bpm) maxPoint = points[i];
    }
    if (identical(minPoint, maxPoint)) {
      result.add(minPoint);
    } else if (minPoint.ts <= maxPoint.ts) {
      result.add(minPoint);
      result.add(maxPoint);
    } else {
      result.add(maxPoint);
      result.add(minPoint);
    }
  }
  return result;
}

/// Computes footer stats over all samples, including total gap time.
SessionStats computeStats(List<HrPoint> points, {int gapMs = sessionGapThresholdMs}) {
  if (points.isEmpty) {
    return const SessionStats(count: 0, avg: 0, max: 0, min: 0);
  }
  var sum = 0;
  var maxBpm = points.first.bpm;
  var minBpm = points.first.bpm;
  var gapTotal = 0;
  for (var i = 0; i < points.length; i++) {
    final bpm = points[i].bpm;
    sum += bpm;
    if (bpm > maxBpm) maxBpm = bpm;
    if (bpm < minBpm) minBpm = bpm;
    if (i > 0) {
      final delta = points[i].ts - points[i - 1].ts;
      if (delta > gapMs) gapTotal += delta;
    }
  }
  return SessionStats(
    count: points.length,
    avg: (sum / points.length).round(),
    max: maxBpm,
    min: minBpm,
    gapMs: gapTotal,
  );
}

/// Spans overlapping [start, end], clipped to that range.
List<ForwardSpan> clipSpans(List<ForwardSpan> spans, DateTime start, DateTime end) {
  final result = <ForwardSpan>[];
  for (final span in spans) {
    if (span.end.isBefore(start) || span.start.isAfter(end)) continue;
    result.add(ForwardSpan(
      start: span.start.isBefore(start) ? start : span.start,
      end: span.end.isAfter(end) ? end : span.end,
      profile: span.profile,
    ));
  }
  return result;
}
