import 'dart:async';
import 'dart:io';

import '../core/log_buffer.dart';
import '../l10n/system_l10n.dart';

import '../models/heart_rate_sample.dart';
import '../models/sink_config.dart';
import '../models/sink_status.dart';
import 'heart_rate_sink.dart';
import 'payload_template.dart';

/// WebSocket server broadcasting each sample (rendered through the payload
/// template) to every connected client.
class WsServerSink extends HeartRateSink {
  @override
  final WsServerSinkConfig config;

  final LogBuffer log;

  WsServerSink(this.config, this.log);

  HttpServer? _server;
  final Set<WebSocket> _clients = {};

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
      log.add('WS', 'Server started on port ${config.port}');
    } catch (e) {
      setStatus(SinkStatus.error('$e'));
      log.add('WS', 'Start failed: $e', isError: true);
    }
  }

  Future<void> _handleRequest(HttpRequest request) async {
    if (!WebSocketTransformer.isUpgradeRequest(request)) {
      request.response.statusCode = HttpStatus.badRequest;
      request.response.write('websocket only');
      await request.response.close();
      return;
    }
    try {
      final socket = await WebSocketTransformer.upgrade(request);
      _clients.add(socket);
      _updateClientCount();
      socket.listen(
        (_) {},
        onDone: () {
          _clients.remove(socket);
          _updateClientCount();
        },
        onError: (_) {
          _clients.remove(socket);
          _updateClientCount();
        },
      );
    } catch (e) {
      log.add('WS', 'Upgrade failed: $e', isError: true);
    }
  }

  void _updateClientCount() {
    if (_server != null) {
      setStatus(SinkStatus(SinkState.running, systemL10n().sinkClientsCount(_clients.length)));
    }
  }

  @override
  void onSample(HeartRateSample sample) {
    if (_clients.isEmpty) return;
    final payload = renderPayloadTemplate(config.payloadTemplate, sample);
    for (final client in List.of(_clients)) {
      try {
        client.add(payload);
      } catch (_) {
        _clients.remove(client);
      }
    }
  }

  @override
  Future<void> stop() async {
    for (final client in List.of(_clients)) {
      await client.close();
    }
    _clients.clear();
    await _server?.close(force: true);
    _server = null;
    setStatus(SinkStatus.stopped);
  }
}
