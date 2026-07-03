import 'dart:async';

import '../core/heart_rate_source.dart';
import '../core/log_buffer.dart';
import '../models/heart_rate_sample.dart';
import '../models/hr_session.dart';
import 'session_store.dart';

/// Records every connection session to disk: opens a session file when the
/// source connects, appends each sample, flushes every few seconds and
/// closes the file (with stats footer) when the connection ends.
class SessionRecorder {
  static const _flushInterval = Duration(seconds: 5);

  final SessionStore store;
  final LogBuffer log;

  SessionRecorder({required this.store, required this.log});

  SessionWriter? _writer;
  Timer? _flushTimer;

  void onSourceState(SourceState state, String? detail) {
    if (state == SourceState.connected) {
      if (_writer == null) {
        unawaited(_openSession(detail ?? ''));
      }
    } else {
      unawaited(_closeSession());
    }
  }

  void onSample(HeartRateSample sample) {
    _writer?.add(HrPoint(sample.timestamp.millisecondsSinceEpoch, sample.bpm));
  }

  Future<void> _openSession(String device) async {
    try {
      _writer = await store.startSession(start: DateTime.now(), device: device);
      _flushTimer = Timer.periodic(_flushInterval, (_) => unawaited(_writer?.flush() ?? Future.value()));
      log.add('REC', 'Recording started ($device)');
    } catch (e) {
      log.add('REC', 'Failed to start recording: $e', isError: true);
    }
  }

  Future<void> _closeSession() async {
    final writer = _writer;
    if (writer == null) return;
    _writer = null;
    _flushTimer?.cancel();
    _flushTimer = null;
    try {
      final count = writer.sampleCount;
      await writer.close();
      if (count > 0) {
        log.add('REC', 'Recording saved ($count samples)');
      }
    } catch (e) {
      log.add('REC', 'Failed to save recording: $e', isError: true);
    }
  }

  Future<void> dispose() => _closeSession();
}
