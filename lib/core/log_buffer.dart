import 'package:flutter/foundation.dart';

class LogEntry {
  final DateTime time;
  final String tag;
  final String message;
  final bool isError;

  LogEntry(this.tag, this.message, {this.isError = false}) : time = DateTime.now();
}

/// Fixed-size in-memory log for the debug page.
class LogBuffer extends ChangeNotifier {
  static const _capacity = 500;

  final List<LogEntry> _entries = [];

  List<LogEntry> get entries => List.unmodifiable(_entries);

  void add(String tag, String message, {bool isError = false}) {
    _entries.add(LogEntry(tag, message, isError: isError));
    if (_entries.length > _capacity) {
      _entries.removeRange(0, _entries.length - _capacity);
    }
    notifyListeners();
    if (kDebugMode) {
      debugPrint('[$tag] $message');
    }
  }

  void clear() {
    _entries.clear();
    notifyListeners();
  }
}
