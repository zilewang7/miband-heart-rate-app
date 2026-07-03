/// Recorded heart rate session data. One session = one BLE connection.
library;

/// One recorded sample: epoch millis + bpm.
class HrPoint {
  final int ts;
  final int bpm;

  const HrPoint(this.ts, this.bpm);
}

class SessionStats {
  final int count;
  final int avg;
  final int max;
  final int min;

  /// Total duration of "no data" holes (sample gaps > threshold).
  final int gapMs;

  const SessionStats({
    required this.count,
    required this.avg,
    required this.max,
    required this.min,
    this.gapMs = 0,
  });
}

/// List-page view of a session file: meta line + footer (or recovered end).
class SessionSummary {
  final String id;
  final DateTime start;
  final DateTime end;
  final String device;
  final SessionStats stats;

  const SessionSummary({
    required this.id,
    required this.start,
    required this.end,
    required this.device,
    required this.stats,
  });

  Duration get duration => end.difference(start);
}

/// One forwarding on→off interval, independent of sessions.
class ForwardSpan {
  final DateTime start;
  final DateTime end;
  final String profile;

  const ForwardSpan({required this.start, required this.end, required this.profile});
}
