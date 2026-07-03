import 'package:flutter/foundation.dart';

import '../models/heart_rate_sample.dart';
import 'heart_rate_source.dart';

/// UI-facing state: latest sample, recent history and source status.
class HeartRateHub extends ChangeNotifier {
  static const historyWindow = Duration(minutes: 5);

  HeartRateSample? _latest;
  final List<HeartRateSample> _history = [];
  SourceState _sourceState = SourceState.stopped;
  String? _sourceDetail;

  HeartRateSample? get latest => _latest;
  List<HeartRateSample> get history => List.unmodifiable(_history);
  SourceState get sourceState => _sourceState;
  String? get sourceDetail => _sourceDetail;

  void push(HeartRateSample sample) {
    _latest = sample;
    _history.add(sample);
    final cutoff = sample.timestamp.subtract(historyWindow);
    while (_history.isNotEmpty && _history.first.timestamp.isBefore(cutoff)) {
      _history.removeAt(0);
    }
    notifyListeners();
  }

  void setSourceState(SourceState state, String? detail) {
    _sourceState = state;
    _sourceDetail = detail;
    notifyListeners();
  }

  void reset() {
    _latest = null;
    _history.clear();
    _sourceState = SourceState.stopped;
    _sourceDetail = null;
    notifyListeners();
  }
}
