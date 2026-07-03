import 'package:flutter_test/flutter_test.dart';
import 'package:miband_heart_rate/models/profile.dart';
import 'package:miband_heart_rate/models/sink_config.dart';

void main() {
  group('SinkConfig JSON round-trip', () {
    test('osc keeps mappings and transforms', () {
      final config = OscSinkConfig(
        id: 'a',
        label: 'Quest',
        host: '192.168.1.50',
        port: 9001,
        throttleMs: 500,
        mappings: [
          OscParamMapping(address: '/avatar/parameters/HR', format: OscValueFormat.intRaw),
          OscParamMapping(address: '/x', format: OscValueFormat.floatNormalized, min: 50, max: 180),
          OscParamMapping(address: '/y', format: OscValueFormat.boolAbove, threshold: 120),
        ],
      );

      final restored = SinkConfig.fromJson(config.toJson()) as OscSinkConfig;
      expect(restored.host, '192.168.1.50');
      expect(restored.port, 9001);
      expect(restored.throttleMs, 500);
      expect(restored.mappings, hasLength(3));
      expect(restored.mappings[1].format, OscValueFormat.floatNormalized);
      expect(restored.mappings[1].min, 50);
      expect(restored.mappings[2].threshold, 120);
    });

    test('every kind round-trips through the sealed factory', () {
      final configs = <SinkConfig>[
        OscSinkConfig(id: '1'),
        HttpServerSinkConfig(id: '2', port: 8080),
        WsServerSinkConfig(id: '3', payloadTemplate: '{{bpm}}'),
        HttpPushSinkConfig(id: '4', url: 'https://example.com', method: 'PUT', intervalMs: 1000),
        MqttSinkConfig(id: '5', host: 'broker', topic: 'hr', qos: 2),
      ];
      for (final config in configs) {
        final restored = SinkConfig.fromJson(config.toJson());
        expect(restored.runtimeType, config.runtimeType);
        expect(restored.toJson(), config.toJson());
      }
    });

    test('unknown kind throws', () {
      expect(() => SinkConfig.fromJson({'kind': 'nope', 'id': 'x'}), throwsFormatException);
    });
  });

  test('Profile round-trip and clone independence', () {
    final profile = Profile(id: 'p1', name: 'VRChat', sinks: [OscSinkConfig(id: 's1')]);
    final restored = Profile.fromJson(profile.toJson());
    expect(restored.name, 'VRChat');
    expect(restored.sinks.single, isA<OscSinkConfig>());

    final copy = profile.clone(newId: 'p2', newName: '副本');
    (copy.sinks.single as OscSinkConfig).host = 'changed';
    expect((profile.sinks.single as OscSinkConfig).host, isNot('changed'));
  });
}
