import 'package:flutter/foundation.dart';

import '../models/heart_rate_sample.dart';
import '../models/sink_config.dart';
import '../models/sink_status.dart';

/// One running output channel. Implementations must never throw from
/// [onSample]; report failures through [status] instead so one bad channel
/// cannot break the others.
abstract class HeartRateSink {
  final ValueNotifier<SinkStatus> status = ValueNotifier(SinkStatus.stopped);

  SinkConfig get config;

  Future<void> start();

  Future<void> stop();

  void onSample(HeartRateSample sample);

  @protected
  void setStatus(SinkStatus value) {
    status.value = value;
  }
}
