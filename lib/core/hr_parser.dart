import '../models/heart_rate_sample.dart';

/// Parses a BLE Heart Rate Measurement (0x2A37) notification payload.
///
/// Flags byte layout (Bluetooth spec):
///   bit0: value format, 0 = uint8, 1 = uint16 little-endian
///   bit1: sensor contact detected
///   bit2: sensor contact feature supported
///
/// Returns null when the payload is too short to contain a value.
HeartRateSample? parseHeartRateMeasurement(List<int> data, DateTime timestamp) {
  if (data.length < 2) return null;

  final flags = data[0];
  final isUint16 = flags & 0x01 != 0;

  int bpm;
  if (isUint16) {
    if (data.length < 3) return null;
    bpm = data[1] | (data[2] << 8);
  } else {
    bpm = data[1];
  }

  bool? sensorContact;
  if (flags & 0x04 != 0) {
    sensorContact = flags & 0x02 != 0;
  }

  return HeartRateSample(bpm: bpm, sensorContact: sensorContact, timestamp: timestamp);
}
