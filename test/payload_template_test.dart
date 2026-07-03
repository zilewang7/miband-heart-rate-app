import 'package:flutter_test/flutter_test.dart';
import 'package:miband_heart_rate/models/heart_rate_sample.dart';
import 'package:miband_heart_rate/sinks/payload_template.dart';

void main() {
  test('renderPayloadTemplate replaces all placeholders', () {
    final sample = HeartRateSample(bpm: 88, timestamp: DateTime.utc(2026, 7, 2, 12, 0, 0));
    expect(
      renderPayloadTemplate('{"bpm":{{bpm}},"ts":{{ts}},"at":"{{iso}}"}', sample),
      '{"bpm":88,"ts":${sample.timestamp.millisecondsSinceEpoch},"at":"2026-07-02T12:00:00.000Z"}',
    );
    expect(renderPayloadTemplate('{{bpm}} {{bpm}}', sample), '88 88');
    expect(renderPayloadTemplate('no placeholder', sample), 'no placeholder');
  });
}
