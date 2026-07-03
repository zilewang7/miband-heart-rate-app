import 'dart:io';

import '../core/log_buffer.dart';
import '../l10n/system_l10n.dart';

import '../models/heart_rate_sample.dart';
import '../models/sink_config.dart';
import '../models/sink_status.dart';
import '../osc/osc_encoder.dart';
import 'heart_rate_sink.dart';

class OscSink extends HeartRateSink {
  @override
  final OscSinkConfig config;

  final LogBuffer log;

  OscSink(this.config, this.log);

  RawDatagramSocket? _socket;
  InternetAddress? _target;
  DateTime _lastSent = DateTime.fromMillisecondsSinceEpoch(0);
  int _sentCount = 0;

  @override
  Future<void> start() async {
    setStatus(SinkStatus.starting);
    try {
      if (config.host.trim().isEmpty) {
        throw ArgumentError(systemL10n().sinkTargetEmpty);
      }
      _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      _target = await _resolve(config.host.trim());
      _sentCount = 0;
      setStatus(SinkStatus.running);
      log.add('OSC', 'Ready: ${_target!.address}:${config.port}');
    } catch (e) {
      setStatus(SinkStatus.error('$e'));
      log.add('OSC', 'Start failed: $e', isError: true);
    }
  }

  Future<InternetAddress> _resolve(String host) async {
    final direct = InternetAddress.tryParse(host);
    if (direct != null) return direct;
    final resolved = await InternetAddress.lookup(host);
    if (resolved.isEmpty) throw SocketException('Cannot resolve $host');
    return resolved.first;
  }

  @override
  void onSample(HeartRateSample sample) {
    final socket = _socket;
    final target = _target;
    if (socket == null || target == null) return;

    final now = DateTime.now();
    if (config.throttleMs > 0 && now.difference(_lastSent).inMilliseconds < config.throttleMs) {
      return;
    }
    _lastSent = now;

    try {
      for (final mapping in config.mappings) {
        final packet = encodeOscMessage(mapping.address, [_valueFor(mapping, sample.bpm)]);
        socket.send(packet, target, config.port);
      }
      _sentCount++;
      if (status.value.state != SinkState.running || _sentCount % 30 == 0) {
        setStatus(SinkStatus(SinkState.running, systemL10n().sinkSentCount(_sentCount)));
      }
    } catch (e) {
      setStatus(SinkStatus.error('$e'));
    }
  }

  OscArg _valueFor(OscParamMapping mapping, int bpm) {
    return switch (mapping.format) {
      OscValueFormat.intRaw => OscInt(bpm),
      OscValueFormat.floatRaw => OscFloat(bpm.toDouble()),
      OscValueFormat.floatNormalized => OscFloat(
          ((bpm - mapping.min) / (mapping.max - mapping.min)).clamp(0.0, 1.0),
        ),
      OscValueFormat.floatCentered => OscFloat((bpm / 127.5 - 1).clamp(-1.0, 1.0)),
      OscValueFormat.boolAbove => OscBool(bpm > mapping.threshold),
    };
  }

  @override
  Future<void> stop() async {
    _socket?.close();
    _socket = null;
    setStatus(SinkStatus.stopped);
  }
}
