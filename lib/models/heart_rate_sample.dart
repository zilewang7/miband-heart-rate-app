/// A single heart rate measurement pushed from a source.
class HeartRateSample {
  final int bpm;

  /// From BLE flags: whether the band reports skin contact. Null if unsupported.
  final bool? sensorContact;

  final DateTime timestamp;

  const HeartRateSample({
    required this.bpm,
    required this.timestamp,
    this.sensorContact,
  });
}
