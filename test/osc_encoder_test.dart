import 'package:flutter_test/flutter_test.dart';
import 'package:miband_heart_rate/osc/osc_encoder.dart';

void main() {
  group('encodeOscMessage', () {
    test('int message matches OSC 1.0 byte layout', () {
      final bytes = encodeOscMessage('/hr', [const OscInt(72)]);
      expect(bytes, [
        0x2F, 0x68, 0x72, 0x00, // "/hr" + NUL (4-aligned)
        0x2C, 0x69, 0x00, 0x00, // ",i" + 2 NULs
        0x00, 0x00, 0x00, 0x48, // 72 big-endian
      ]);
    });

    test('address padding always terminates with at least one NUL', () {
      // 4-char address needs 4 more padding bytes.
      final bytes = encodeOscMessage('/abc', [const OscInt(1)]);
      expect(bytes.length, 8 + 4 + 4);
      expect(bytes.sublist(4, 8), [0x00, 0x00, 0x00, 0x00]);
    });

    test('float message', () {
      final bytes = encodeOscMessage('/f', [const OscFloat(1.0)]);
      expect(bytes.sublist(0, 4), [0x2F, 0x66, 0x00, 0x00]);
      expect(bytes.sublist(4, 8), [0x2C, 0x66, 0x00, 0x00]);
      expect(bytes.sublist(8), [0x3F, 0x80, 0x00, 0x00]); // 1.0f big-endian
    });

    test('bool arguments live in the type tag with no payload', () {
      final t = encodeOscMessage('/b', [const OscBool(true)]);
      expect(t.sublist(4, 8), [0x2C, 0x54, 0x00, 0x00]); // ",T"
      expect(t.length, 8);

      final f = encodeOscMessage('/b', [const OscBool(false)]);
      expect(f.sublist(4, 8), [0x2C, 0x46, 0x00, 0x00]); // ",F"
    });

    test('multiple args', () {
      final bytes = encodeOscMessage('/multi', [const OscInt(60), const OscFloat(0.5)]);
      // "/multi" -> 8 bytes, ",if" -> 4 bytes, int 4 + float 4
      expect(bytes.length, 20);
      expect(bytes.sublist(8, 12), [0x2C, 0x69, 0x66, 0x00]);
    });
  });
}
