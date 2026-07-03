import 'dart:convert';
import 'dart:io';

import '../core/session_math.dart';
import '../models/hr_session.dart';

/// File-backed session storage. One JSONL file per session:
/// ```
/// {"v":1,"type":"meta","start":<ms>,"device":"..."}
/// [<ts ms>,<bpm>]
/// ...
/// {"type":"end","end":<ms>,"count":..,"avg":..,"max":..,"min":..,"gapMs":..}
/// ```
/// Samples are appended and flushed periodically, so a killed app loses at
/// most a few seconds; files without a footer are healed by [recover].
class SessionStore {
  static const mergeGapLimit = Duration(minutes: 10);
  static const _spansFileName = 'forward_spans.jsonl';

  final Directory dir;

  SessionStore(this.dir);

  File _sessionFile(String id) => File('${dir.path}/$id.jsonl');

  File get _spansFile => File('${dir.path}/$_spansFileName');

  // ---- Recording ----

  Future<SessionWriter> startSession({required DateTime start, required String device}) async {
    await dir.create(recursive: true);
    final id = 's${start.millisecondsSinceEpoch}';
    final file = _sessionFile(id);
    final sink = file.openWrite(mode: FileMode.append);
    sink.writeln(jsonEncode({
      'v': 1,
      'type': 'meta',
      'start': start.millisecondsSinceEpoch,
      'device': device,
    }));
    await sink.flush();
    return SessionWriter._(id, file, sink);
  }

  Future<void> appendSpanStart(DateTime time, String profile) async {
    await dir.create(recursive: true);
    final sink = _spansFile.openWrite(mode: FileMode.append);
    sink.writeln(jsonEncode({'type': 'start', 'ts': time.millisecondsSinceEpoch, 'profile': profile}));
    await sink.flush();
    await sink.close();
  }

  Future<void> appendSpanStop(DateTime time) async {
    await dir.create(recursive: true);
    final sink = _spansFile.openWrite(mode: FileMode.append);
    sink.writeln(jsonEncode({'type': 'stop', 'ts': time.millisecondsSinceEpoch}));
    await sink.flush();
    await sink.close();
  }

  // ---- Reading ----

  Future<List<SessionSummary>> listSummaries() async {
    if (!await dir.exists()) return [];
    final summaries = <SessionSummary>[];
    await for (final entity in dir.list()) {
      if (entity is! File || !entity.path.endsWith('.jsonl') || entity.path.endsWith(_spansFileName)) {
        continue;
      }
      final summary = await _readSummary(entity);
      if (summary != null) {
        summaries.add(summary);
      }
    }
    summaries.sort((a, b) => b.start.compareTo(a.start));
    return summaries;
  }

  Future<SessionSummary?> _readSummary(File file) async {
    final lines = await _readLines(file);
    final meta = _parseMeta(lines);
    if (meta == null) return null;
    final (start, device) = meta;
    final id = _idOf(file);

    final footer = _parseFooter(lines);
    if (footer != null) {
      return SessionSummary(id: id, start: start, device: device, end: footer.$1, stats: footer.$2);
    }
    // No footer (unclosed/killed): derive from samples on the fly.
    final points = _parsePoints(lines);
    if (points.isEmpty) return null;
    return SessionSummary(
      id: id,
      start: start,
      device: device,
      end: DateTime.fromMillisecondsSinceEpoch(points.last.ts),
      stats: computeStats(points),
    );
  }

  Future<List<HrPoint>> readPoints(String id) async {
    final file = _sessionFile(id);
    if (!await file.exists()) return [];
    return _parsePoints(await _readLines(file));
  }

  /// All recorded forwarding spans. An unpaired trailing `start` is closed
  /// with [openEnd] (pass "now" while forwarding is running), or dropped.
  Future<List<ForwardSpan>> readSpans({DateTime? openEnd}) async {
    final file = _spansFile;
    if (!await file.exists()) return [];
    final spans = <ForwardSpan>[];
    DateTime? pendingStart;
    var pendingProfile = '';
    for (final line in await _readLines(file)) {
      final json = _tryDecodeMap(line);
      if (json == null) continue;
      final ts = (json['ts'] as num?)?.toInt();
      if (ts == null) continue;
      final time = DateTime.fromMillisecondsSinceEpoch(ts);
      if (json['type'] == 'start') {
        pendingStart = time;
        pendingProfile = json['profile'] as String? ?? '';
      } else if (json['type'] == 'stop' && pendingStart != null) {
        spans.add(ForwardSpan(start: pendingStart, end: time, profile: pendingProfile));
        pendingStart = null;
      }
    }
    if (pendingStart != null && openEnd != null && openEnd.isAfter(pendingStart)) {
      spans.add(ForwardSpan(start: pendingStart, end: openEnd, profile: pendingProfile));
    }
    return spans;
  }

  // ---- Maintenance ----

  /// Heals files left by an abnormal exit: writes the missing footer using
  /// the last sample as end time, deletes sample-less files, and closes an
  /// unpaired forwarding `start` event.
  Future<void> recover() async {
    if (!await dir.exists()) return;
    DateTime? latestEnd;
    await for (final entity in dir.list()) {
      if (entity is! File || !entity.path.endsWith('.jsonl') || entity.path.endsWith(_spansFileName)) {
        continue;
      }
      final lines = await _readLines(entity);
      if (_parseMeta(lines) == null) continue;
      final footer = _parseFooter(lines);
      if (footer != null) {
        if (latestEnd == null || footer.$1.isAfter(latestEnd)) latestEnd = footer.$1;
        continue;
      }
      final points = _parsePoints(lines);
      if (points.isEmpty) {
        await entity.delete();
        continue;
      }
      final end = DateTime.fromMillisecondsSinceEpoch(points.last.ts);
      final sink = entity.openWrite(mode: FileMode.append);
      sink.writeln(_footerLine(end, computeStats(points)));
      await sink.flush();
      await sink.close();
      if (latestEnd == null || end.isAfter(latestEnd)) latestEnd = end;
    }
    await _recoverSpans(latestEnd);
  }

  Future<void> _recoverSpans(DateTime? latestSessionEnd) async {
    final file = _spansFile;
    if (!await file.exists()) return;
    final lines = await _readLines(file);
    Map<String, dynamic>? last;
    for (final line in lines.reversed) {
      last = _tryDecodeMap(line);
      if (last != null) break;
    }
    if (last == null || last['type'] != 'start') return;
    final startTs = (last['ts'] as num?)?.toInt() ?? 0;
    final stopTs = (latestSessionEnd != null && latestSessionEnd.millisecondsSinceEpoch > startTs)
        ? latestSessionEnd.millisecondsSinceEpoch
        : startTs;
    await appendSpanStop(DateTime.fromMillisecondsSinceEpoch(stopTs));
  }

  Future<void> deleteSession(String id) async {
    final file = _sessionFile(id);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> deleteAll() async {
    if (!await dir.exists()) return;
    await for (final entity in dir.list()) {
      if (entity is File && entity.path.endsWith('.jsonl')) {
        await entity.delete();
      }
    }
  }

  /// Merges [laterId] into [earlierId] when the gap between them is at most
  /// [mergeGapLimit]. The earlier file keeps its id/meta and is rewritten
  /// with all samples and a fresh footer; the later file is deleted.
  /// The hole between them stays visible as a sample gap.
  Future<void> merge(String earlierId, String laterId) async {
    final earlierFile = _sessionFile(earlierId);
    final laterFile = _sessionFile(laterId);
    final earlierLines = await _readLines(earlierFile);
    final laterLines = await _readLines(laterFile);
    final earlierMeta = _parseMeta(earlierLines);
    if (earlierMeta == null) {
      throw StateError('Corrupted session file: $earlierId');
    }
    final earlierPoints = _parsePoints(earlierLines);
    final laterPoints = _parsePoints(laterLines);
    if (earlierPoints.isEmpty || laterPoints.isEmpty) {
      throw StateError('Cannot merge an empty session');
    }
    final gap = laterPoints.first.ts - earlierPoints.last.ts;
    if (gap < 0) {
      throw StateError('Sessions are out of chronological order');
    }
    if (gap > mergeGapLimit.inMilliseconds) {
      throw StateError('Gap exceeds ${mergeGapLimit.inMinutes} minutes, cannot merge');
    }

    final merged = [...earlierPoints, ...laterPoints];
    final end = DateTime.fromMillisecondsSinceEpoch(merged.last.ts);
    final buffer = StringBuffer();
    buffer.writeln(jsonEncode({
      'v': 1,
      'type': 'meta',
      'start': earlierMeta.$1.millisecondsSinceEpoch,
      'device': earlierMeta.$2,
    }));
    for (final point in merged) {
      buffer.writeln('[${point.ts},${point.bpm}]');
    }
    buffer.writeln(_footerLine(end, computeStats(merged)));
    await earlierFile.writeAsString(buffer.toString());
    await laterFile.delete();
  }

  // ---- Line parsing ----

  static Future<List<String>> _readLines(File file) async {
    try {
      return await file.readAsLines();
    } on FileSystemException {
      return [];
    }
  }

  static String _idOf(File file) {
    final name = file.uri.pathSegments.last;
    return name.substring(0, name.length - '.jsonl'.length);
  }

  static (DateTime, String)? _parseMeta(List<String> lines) {
    for (final line in lines) {
      final json = _tryDecodeMap(line);
      if (json == null) continue;
      if (json['type'] == 'meta' && json['start'] is num) {
        return (
          DateTime.fromMillisecondsSinceEpoch((json['start'] as num).toInt()),
          json['device'] as String? ?? '',
        );
      }
      return null;
    }
    return null;
  }

  static (DateTime, SessionStats)? _parseFooter(List<String> lines) {
    for (final line in lines.reversed) {
      if (line.trim().isEmpty) continue;
      final json = _tryDecodeMap(line);
      if (json == null || json['type'] != 'end' || json['end'] is! num) return null;
      return (
        DateTime.fromMillisecondsSinceEpoch((json['end'] as num).toInt()),
        SessionStats(
          count: (json['count'] as num?)?.toInt() ?? 0,
          avg: (json['avg'] as num?)?.toInt() ?? 0,
          max: (json['max'] as num?)?.toInt() ?? 0,
          min: (json['min'] as num?)?.toInt() ?? 0,
          gapMs: (json['gapMs'] as num?)?.toInt() ?? 0,
        ),
      );
    }
    return null;
  }

  static List<HrPoint> _parsePoints(List<String> lines) {
    final points = <HrPoint>[];
    for (final line in lines) {
      if (!line.startsWith('[')) continue;
      try {
        final pair = jsonDecode(line) as List;
        points.add(HrPoint((pair[0] as num).toInt(), (pair[1] as num).toInt()));
      } catch (_) {
        // Skip corrupted (e.g. half-written) lines.
      }
    }
    return points;
  }

  static Map<String, dynamic>? _tryDecodeMap(String line) {
    if (!line.startsWith('{')) return null;
    try {
      return jsonDecode(line) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static String _footerLine(DateTime end, SessionStats stats) {
    return jsonEncode({
      'type': 'end',
      'end': end.millisecondsSinceEpoch,
      'count': stats.count,
      'avg': stats.avg,
      'max': stats.max,
      'min': stats.min,
      'gapMs': stats.gapMs,
    });
  }
}

/// Append handle for the session being recorded. Call [add] per sample,
/// [flush] periodically and [close] with the end time; a file that never
/// got samples is deleted on close.
class SessionWriter {
  final String id;
  final File _file;
  final IOSink _sink;
  final List<HrPoint> _points = [];
  bool _closed = false;

  SessionWriter._(this.id, this._file, this._sink);

  int get sampleCount => _points.length;

  void add(HrPoint point) {
    if (_closed) return;
    _points.add(point);
    _sink.writeln('[${point.ts},${point.bpm}]');
  }

  Future<void> flush() async {
    if (_closed) return;
    await _sink.flush();
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    if (_points.isEmpty) {
      await _sink.close();
      try {
        await _file.delete();
      } catch (_) {
        // Nothing recorded and already gone: fine.
      }
      return;
    }
    final end = DateTime.fromMillisecondsSinceEpoch(_points.last.ts);
    _sink.writeln(SessionStore._footerLine(end, computeStats(_points)));
    await _sink.flush();
    await _sink.close();
  }
}
