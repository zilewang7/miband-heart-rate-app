import 'dart:async';
import 'dart:math';

import '../l10n/system_l10n.dart';
import '../models/heart_rate_sample.dart';
import 'heart_rate_source.dart';

/// Emits a slow sine wave around 80 bpm once per second, for testing
/// sinks and UI without a band.
class MockHeartRateSource implements HeartRateSource {
  Timer? _timer;
  int _tick = 0;

  @override
  Future<void> start({
    required void Function(HeartRateSample sample) onSample,
    required void Function(SourceState state, String? detail) onState,
  }) async {
    onState(SourceState.connected, systemL10n().mockSourceName);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _tick++;
      final bpm = (80 + 25 * sin(_tick / 15)).round();
      onSample(HeartRateSample(bpm: bpm, sensorContact: true, timestamp: DateTime.now()));
    });
  }

  @override
  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
  }
}
