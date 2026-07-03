import '../models/heart_rate_sample.dart';

enum SourceState { stopped, scanning, connecting, connected, reconnecting, noPermission }

/// A producer of heart rate samples (BLE band or mock generator).
abstract class HeartRateSource {
  Future<void> start({
    required void Function(HeartRateSample sample) onSample,
    required void Function(SourceState state, String? detail) onState,
  });

  Future<void> stop();
}
