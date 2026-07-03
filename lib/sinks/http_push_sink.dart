import 'dart:async';
import 'dart:io';

import '../core/log_buffer.dart';
import '../l10n/system_l10n.dart';

import '../models/heart_rate_sample.dart';
import '../models/sink_config.dart';
import '../models/sink_status.dart';
import 'heart_rate_sink.dart';
import 'payload_template.dart';

/// Pushes samples to a user-configured URL, either per sample or on a
/// fixed interval. Failures mark the sink red but pushing keeps retrying.
class HttpPushSink extends HeartRateSink {
  @override
  final HttpPushSinkConfig config;

  final LogBuffer log;

  HttpPushSink(this.config, this.log);

  final HttpClient _client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
  Timer? _timer;
  HeartRateSample? _latest;
  int? _lastPushedBpm;
  bool _pushing = false;
  int _sentCount = 0;

  @override
  Future<void> start() async {
    setStatus(SinkStatus.starting);
    final uri = Uri.tryParse(config.url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      setStatus(SinkStatus.error(systemL10n().sinkInvalidUrl(config.url)));
      return;
    }
    if (config.intervalMs > 0) {
      _timer = Timer.periodic(Duration(milliseconds: config.intervalMs), (_) {
        final sample = _latest;
        if (sample != null) {
          unawaited(_push(sample));
        }
      });
    }
    setStatus(SinkStatus.running);
    log.add('PUSH', 'Ready: ${config.method} ${config.url}');
  }

  @override
  void onSample(HeartRateSample sample) {
    _latest = sample;
    if (config.intervalMs > 0) return;
    if (config.onChangeOnly && sample.bpm == _lastPushedBpm) return;
    unawaited(_push(sample));
  }

  Future<void> _push(HeartRateSample sample) async {
    if (_pushing) return; // Do not queue up requests behind a slow endpoint.
    _pushing = true;
    try {
      final request = await _client.openUrl(config.method, Uri.parse(config.url));
      if (config.method != 'GET') {
        request.headers.contentType = ContentType.parse(config.contentType);
        request.write(renderPayloadTemplate(config.bodyTemplate, sample));
      }
      final response = await request.close();
      await response.drain<void>();
      _lastPushedBpm = sample.bpm;
      _sentCount++;
      if (response.statusCode >= 400) {
        setStatus(SinkStatus.error('HTTP ${response.statusCode}'));
      } else if (status.value.state != SinkState.running || _sentCount % 30 == 0) {
        setStatus(SinkStatus(SinkState.running, systemL10n().sinkPushedCount(_sentCount)));
      }
    } catch (e) {
      setStatus(SinkStatus.error('$e'));
    } finally {
      _pushing = false;
    }
  }

  @override
  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
    _client.close(force: true);
    setStatus(SinkStatus.stopped);
  }
}
