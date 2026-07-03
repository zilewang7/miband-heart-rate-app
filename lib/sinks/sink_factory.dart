import '../core/log_buffer.dart';
import '../models/sink_config.dart';
import 'heart_rate_sink.dart';
import 'http_push_sink.dart';
import 'http_server_sink.dart';
import 'mqtt_sink.dart';
import 'osc_sink.dart';
import 'ws_server_sink.dart';

/// Creates a fresh sink instance for a config. Sinks are single-use:
/// build → start → stop → discard.
HeartRateSink createSink(SinkConfig config, LogBuffer log) {
  return switch (config) {
    OscSinkConfig() => OscSink(config, log),
    HttpServerSinkConfig() => HttpServerSink(config, log),
    WsServerSinkConfig() => WsServerSink(config, log),
    HttpPushSinkConfig() => HttpPushSink(config, log),
    MqttSinkConfig() => MqttSink(config, log),
  };
}
