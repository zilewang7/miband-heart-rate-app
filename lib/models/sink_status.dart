enum SinkState { stopped, starting, running, error }

class SinkStatus {
  final SinkState state;

  /// Human readable detail: last error message or send statistics.
  final String? detail;

  const SinkStatus(this.state, [this.detail]);

  static const stopped = SinkStatus(SinkState.stopped);
  static const starting = SinkStatus(SinkState.starting);
  static const running = SinkStatus(SinkState.running);

  factory SinkStatus.error(String message) => SinkStatus(SinkState.error, message);

  bool get isRunning => state == SinkState.running;
}
