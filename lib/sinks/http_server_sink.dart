import 'dart:async';
import 'dart:io';

import '../core/log_buffer.dart';
import '../models/heart_rate_sample.dart';
import '../models/sink_config.dart';
import '../models/sink_status.dart';
import 'heart_rate_sink.dart';
import 'widget_page_html.dart';

/// LAN HTTP server:
///   GET /          OBS widget page
///   GET /heartrate long-polling, replies with a bare JSON number on the
///                  next sample (protocol of miband-heart-rate-osc)
///   GET /json      {"bpm":72,"measured_at":"..."} for HRCounter WebRequest
class HttpServerSink extends HeartRateSink {
  @override
  final HttpServerSinkConfig config;

  final LogBuffer log;

  HttpServerSink(this.config, this.log);

  HttpServer? _server;
  HeartRateSample? _latest;
  final List<Completer<HeartRateSample>> _waiters = [];

  @override
  Future<void> start() async {
    setStatus(SinkStatus.starting);
    try {
      final server = await HttpServer.bind(InternetAddress.anyIPv4, config.port);
      _server = server;
      server.listen(_handleRequest, onError: (Object e) {
        setStatus(SinkStatus.error('$e'));
      });
      setStatus(SinkStatus.running);
      log.add('HTTP', 'Server started on port ${config.port}');
    } catch (e) {
      setStatus(SinkStatus.error('$e'));
      log.add('HTTP', 'Start failed: $e', isError: true);
    }
  }

  Future<void> _handleRequest(HttpRequest request) async {
    final response = request.response;
    response.headers.set('Access-Control-Allow-Origin', '*');
    try {
      if (request.method != 'GET') {
        response.statusCode = HttpStatus.methodNotAllowed;
        return;
      }
      switch (request.uri.path) {
        case '/':
          response.headers.contentType = ContentType.html;
          response.write(widgetPageHtml);
        case '/heartrate':
          final sample = await _nextSample();
          response.headers.contentType = ContentType.json;
          response.write(sample.bpm.toString());
        case '/json':
          final sample = _latest;
          if (sample == null) {
            response.statusCode = HttpStatus.noContent;
          } else {
            response.headers.contentType = ContentType.json;
            response.write(
              '{"bpm":${sample.bpm},"measured_at":"${sample.timestamp.toUtc().toIso8601String()}"}',
            );
          }
        default:
          response.statusCode = HttpStatus.notFound;
          response.write('not found');
      }
    } catch (e) {
      log.add('HTTP', 'Request failed: $e', isError: true);
    } finally {
      await response.close();
    }
  }

  Future<HeartRateSample> _nextSample() {
    final completer = Completer<HeartRateSample>();
    _waiters.add(completer);
    return completer.future;
  }

  @override
  void onSample(HeartRateSample sample) {
    _latest = sample;
    if (_waiters.isEmpty) return;
    final waiters = List.of(_waiters);
    _waiters.clear();
    for (final waiter in waiters) {
      waiter.complete(sample);
    }
  }

  @override
  Future<void> stop() async {
    // Unblock pending long-polls with the last known value before closing.
    final latest = _latest;
    if (latest != null) {
      onSample(latest);
    }
    _waiters.clear();
    await _server?.close(force: true);
    _server = null;
    setStatus(SinkStatus.stopped);
  }
}
