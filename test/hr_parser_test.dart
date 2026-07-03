import 'package:flutter_test/flutter_test.dart';
import 'package:miband_heart_rate/core/hr_parser.dart';

void main() {
  final now = DateTime(2026, 7, 2);

  group('parseHeartRateMeasurement', () {
    test('uint8 value without contact bits', () {
      final sample = parseHeartRateMeasurement([0x00, 72], now);
      expect(sample!.bpm, 72);
      expect(sample.sensorContact, isNull);
    });

    test('uint16 value (flag bit0)', () {
      final sample = parseHeartRateMeasurement([0x01, 0x2C, 0x01], now);
      expect(sample!.bpm, 300);
    });

    test('sensor contact supported and detected', () {
      final sample = parseHeartRateMeasurement([0x06, 65], now);
      expect(sample!.bpm, 65);
      expect(sample.sensorContact, isTrue);
    });

    test('sensor contact supported but not detected', () {
      final sample = parseHeartRateMeasurement([0x04, 65], now);
      expect(sample!.sensorContact, isFalse);
    });

    test('too short payload returns null', () {
      expect(parseHeartRateMeasurement([0x00], now), isNull);
      expect(parseHeartRateMeasurement([0x01, 72], now), isNull);
      expect(parseHeartRateMeasurement([], now), isNull);
    });
  });
}
