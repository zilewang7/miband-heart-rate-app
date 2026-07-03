import 'dart:async';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import '../core/log_buffer.dart';
import '../l10n/system_l10n.dart';

import '../models/heart_rate_sample.dart';
import '../models/sink_config.dart';
import '../models/sink_status.dart';
import 'heart_rate_sink.dart';
import 'payload_template.dart';

class MqttSink extends HeartRateSink {
  @override
  final MqttSinkConfig config;

  final LogBuffer log;

  MqttSink(this.config, this.log);

  MqttServerClient? _client;
  int _sentCount = 0;

  @override
  Future<void> start() async {
    setStatus(SinkStatus.starting);
    if (config.host.trim().isEmpty) {
      setStatus(SinkStatus.error(systemL10n().sinkBrokerEmpty));
      return;
    }

    final client = MqttServerClient.withPort(config.host.trim(), config.clientId, config.port);
    client.autoReconnect = true;
    client.keepAlivePeriod = 30;
    client.onConnected = () {
      setStatus(SinkStatus.running);
      log.add('MQTT', 'Connected to ${config.host}:${config.port}');
    };
    client.onDisconnected = () {
      // autoReconnect keeps trying; surface the gap to the UI.
      if (_client != null) {
        setStatus(SinkStatus.error(systemL10n().sinkReconnecting));
      }
    };
    _client = client;

    try {
      final username = config.username.isEmpty ? null : config.username;
      final password = config.password.isEmpty ? null : config.password;
      await client.connect(username, password);
    } catch (e) {
      setStatus(SinkStatus.error('$e'));
      log.add('MQTT', 'Connect failed: $e', isError: true);
      client.disconnect();
    }
  }

  @override
  void onSample(HeartRateSample sample) {
    final client = _client;
    if (client == null || client.connectionStatus?.state != MqttConnectionState.connected) {
      return;
    }
    try {
      final builder = MqttClientPayloadBuilder();
      builder.addUTF8String(renderPayloadTemplate(config.payloadTemplate, sample));
      client.publishMessage(config.topic, _qos, builder.payload!);
      _sentCount++;
      if (_sentCount % 30 == 0) {
        setStatus(SinkStatus(SinkState.running, systemL10n().sinkPublishedCount(_sentCount)));
      }
    } catch (e) {
      setStatus(SinkStatus.error('$e'));
    }
  }

  MqttQos get _qos => switch (config.qos) {
        1 => MqttQos.atLeastOnce,
        2 => MqttQos.exactlyOnce,
        _ => MqttQos.atMostOnce,
      };

  @override
  Future<void> stop() async {
    final client = _client;
    _client = null;
    client?.disconnect();
    setStatus(SinkStatus.stopped);
  }
}
